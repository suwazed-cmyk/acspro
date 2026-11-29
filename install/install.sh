#!/usr/bin/env bash
# Installer ACS-Pro (GenieACS) — Ubuntu 22.04/24.04 & Debian 12
# Mengikuti panduan resmi: https://docs.genieacs.com/en/latest/installation-guide.html
# Jalankan sebagai root:  sudo bash install/install.sh
#
# Pemasangan ACS-Pro TANPA pertanyaan apa pun, dilengkapi progress
# bar 0-100%, dan berhenti di ACS-Pro. Panel dikembangkan sebagai
# proyek terpisah dan tidak termasuk repo ini.
set -euo pipefail

# Serba non-interaktif: tidak ada tombol/prompt konfirmasi di mana pun.
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a
export APT_LISTCHANGES_FRONTEND=none

if [[ $EUID -ne 0 ]]; then echo "Jalankan sebagai root (sudo)."; exit 1; fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"

# Deteksi codename untuk repo MongoDB
. /etc/os-release
case "$VERSION_CODENAME" in
  jammy|noble) MONGO_REPO="deb [ signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu ${VERSION_CODENAME}/mongodb-org/7.0 multiverse" ;;
  bookworm)    MONGO_REPO="deb [ signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/debian bookworm/mongodb-org/7.0 main" ;;
  *) echo "OS tidak didukung skrip ini: $PRETTY_NAME (pakai panduan manual docs/01)"; exit 1 ;;
esac

# ================= Progress bar 0-100% =================
# Setiap tahap punya bobot persen. Selama tahap berjalan, bar merayap
# perlahan mendekati bobot akhir tahap itu; saat tahap selesai bar
# melompat tepat ke bobotnya. Output perintah tahap disimpan ke log
# agar bar bersih; bila tahap gagal, ekor log ditampilkan dan
# installer berhenti dengan kode yang sama. Bila stdout bukan
# terminal (mis. keluaran disalurkan ke berkas), tampil garis biasa.
LOG_INSTAL="/tmp/acspro-install.log"
: > "$LOG_INSTAL"
PERSEN=0
ANIM_PID=""
gambar_bar() {
  local p=$1 terisi=$(( $1 * 30 / 100 )) bar="" i
  for ((i = 0; i < terisi; i++)); do bar+="█"; done
  for ((i = terisi; i < 30; i++)); do bar+="░"; done
  printf '\r[%s] %3d%%  %s\033[K' "$bar" "$p" "$2"
}
hentikan_anim() {
  if [[ -n "$ANIM_PID" ]]; then
    kill "$ANIM_PID" 2>/dev/null || true
    wait "$ANIM_PID" 2>/dev/null || true
    ANIM_PID=""
  fi
}
trap hentikan_anim EXIT
langkah() { # $1 label  $2 persen-akhir tahap  $3 fungsi tahap
  local label="$1" target="$2" fn="$3" mulai=$PERSEN rc=0
  if [[ -t 1 ]]; then
    (
      ANIM_P=$mulai
      while (( ANIM_P < target - 1 )); do
        gambar_bar "$ANIM_P" "$label"
        sleep 2
        ANIM_P=$((ANIM_P + 1))
      done
    ) &
    ANIM_PID=$!
  else
    echo "==> $label"
  fi
  "$fn" >>"$LOG_INSTAL" 2>&1 || rc=$?
  hentikan_anim
  if (( rc != 0 )); then
    printf '\nGAGAL pada tahap: %s (kode %d). 40 baris terakhir log:\n' "$label" "$rc"
    tail -n 40 "$LOG_INSTAL" || true
    exit "$rc"
  fi
  PERSEN=$target
  if [[ -t 1 ]]; then gambar_bar "$PERSEN" "$label — selesai"; printf '\n'; else echo "    selesai (${PERSEN}%)"; fi
}

# ================= Port layanan ACS-Pro =================
# Port default ACS-Pro (bukan bawaan GenieACS 3000/7547/7557/7567).
# Sebelum dipasang, setiap port diperiksa: bila sudah terpakai
# aplikasi lain di mesin ini, installer otomatis bergeser ke port
# bebas berikutnya — port default milik layanan lain tidak direbut.
# Pada pemasangan ulang, nilai GENIEACS_*_PORT non-default di
# genieacs.env lama dipertahankan apa adanya agar port tidak
# berpindah-pindah. Hasil akhir ditulis ke genieacs.env oleh
# tentukan_port() dan ditampilkan di ringkasan akhir pemasangan.
PORT_UI_DEF=2121
PORT_NBI_DEF=2122
PORT_CWMP_DEF=2123
PORT_FS_DEF=2124
PORT_TERRESERVASI="$PORT_UI_DEF $PORT_NBI_DEF $PORT_CWMP_DEF $PORT_FS_DEF"
PORT_TERISI=""
CATATAN_PORT=""
PORT_UI=$PORT_UI_DEF
PORT_NBI=$PORT_NBI_DEF
PORT_CWMP=$PORT_CWMP_DEF
PORT_FS=$PORT_FS_DEF
ENV_FILE=/opt/genieacs/genieacs.env

port_terpakai() { # $1 nomor port -> benar bila ada listener TCP di sana
  # Listener milik GenieACS sendiri tidak dihitung: pada pemasangan
  # ulang, layanan lama masih berjalan di port milik instalasi ini.
  ss -tlnpH "sport = :$1" 2>/dev/null | grep -v 'genieacs-' | grep -q .
}

pilih_port() { # $1 port default layanan ini; port final di $PORT_HASIL
  PORT_HASIL=$1
  while :; do
    if [[ " $PORT_TERISI " == *" $PORT_HASIL "* ]]; then PORT_HASIL=$((PORT_HASIL + 1)); continue; fi
    if [[ $PORT_HASIL -ne $1 && " $PORT_TERRESERVASI " == *" $PORT_HASIL "* ]]; then PORT_HASIL=$((PORT_HASIL + 1)); continue; fi
    if port_terpakai "$PORT_HASIL"; then PORT_HASIL=$((PORT_HASIL + 1)); continue; fi
    break
  done
  PORT_TERISI="$PORT_TERISI $PORT_HASIL"
}

ambil_port() { # $1 var global tujuan, $2 nama var env, $3 port default
  local tujuan="$1" varenv="$2" def="$3" val=""
  if [[ -f "$ENV_FILE" ]]; then
    val=$(grep -E "^${varenv}=" "$ENV_FILE" | tail -n 1 | cut -d= -f2)
  fi
  if [[ "$val" =~ ^[0-9]+$ && "$val" -ne "$def" ]]; then
    # Nilai non-default di env lama adalah pilihan yang sudah mapan
    # (hasil fallback pemasangan sebelumnya atau setelan manual
    # operator) — pertahankan apa adanya.
    PORT_HASIL=$val
    PORT_TERISI="$PORT_TERISI $val"
  else
    # Belum ada nilai, atau nilainya masih sama dengan default
    # (salinan segar dari genieacs.env.example): tetap lewati
    # pemeriksaan terpakai agar port yang diduduki aplikasi lain
    # digeser, bukan ditabrak.
    pilih_port "$def"
    if [[ $PORT_HASIL -ne $def ]]; then
      CATATAN_PORT="${CATATAN_PORT}CATATAN: port ${varenv} default ${def} sudah terpakai di mesin ini — diganti otomatis ke ${PORT_HASIL}.\n"
    fi
  fi
  printf -v "$tujuan" '%s' "$PORT_HASIL"
}

tentukan_port() {
  # Bibit PORT_TERISI dari nilai env lama lebih dulu, agar port hasil
  # fallback tidak menabrak port layanan lain yang dipertahankan.
  # Hanya nilai NON-default yang dibibitkan: nilai yang sama dengan
  # default akan ditentukan ulang oleh pilih_port dan tidak boleh
  # menghalangi dirinya sendiri.
  local nama varenv val defvar def
  for nama in UI NBI CWMP FS; do
    varenv="GENIEACS_${nama}_PORT"
    defvar="PORT_${nama}_DEF"
    def=${!defvar}
    if [[ -f "$ENV_FILE" ]]; then
      val=$(grep -E "^${varenv}=" "$ENV_FILE" | tail -n 1 | cut -d= -f2)
      [[ "$val" =~ ^[0-9]+$ && "$val" -ne "$def" ]] && PORT_TERISI="$PORT_TERISI $val"
    fi
  done
  ambil_port PORT_UI   GENIEACS_UI_PORT   "$PORT_UI_DEF"
  ambil_port PORT_NBI  GENIEACS_NBI_PORT  "$PORT_NBI_DEF"
  ambil_port PORT_CWMP GENIEACS_CWMP_PORT "$PORT_CWMP_DEF"
  ambil_port PORT_FS   GENIEACS_FS_PORT   "$PORT_FS_DEF"
  # Tulis nilai final ke env (baris lama dibuang dulu agar tidak dobel)
  sed -i -E '/^GENIEACS_(UI|NBI|CWMP|FS)_PORT=/d' "$ENV_FILE"
  {
    echo "# Port layanan ACS-Pro (ditentukan install.sh saat pemasangan)"
    echo "GENIEACS_UI_PORT=$PORT_UI"
    echo "GENIEACS_NBI_PORT=$PORT_NBI"
    echo "GENIEACS_CWMP_PORT=$PORT_CWMP"
    echo "GENIEACS_FS_PORT=$PORT_FS"
  } >> "$ENV_FILE"
}

# ================= Tahap-tahap pemasangan =================
t_alat() {
  apt update && apt -y install curl gnupg git ufw
}
t_node() {
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt -y install nodejs
}
t_mongo() {
  curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | gpg -o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor --yes
  echo "$MONGO_REPO" > /etc/apt/sources.list.d/mongodb-org-7.0.list
  apt update && apt -y install mongodb-org
  systemctl enable --now mongod
}
t_genieacs() {
  npm install -g genieacs@1.2
}
t_env() {
  id genieacs &>/dev/null || useradd --system --no-create-home --user-group genieacs
  mkdir -p /opt/genieacs/ext /var/log/genieacs
  [[ -f /opt/genieacs/genieacs.env ]] || cp "$SCRIPT_DIR/genieacs.env.example" /opt/genieacs/genieacs.env
  # Tentukan port layanan (default ACS-Pro + cek terpakai) dan tulis ke env.
  tentukan_port
  # GENIEACS_UI_JWT_SECRET wajib diisi agar login UI bekerja (v1.2.16) — buat acak otomatis bila belum ada.
  if ! grep -q '^GENIEACS_UI_JWT_SECRET=.\{16,\}' /opt/genieacs/genieacs.env; then
    JWT_SECRET="$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 48)"
    sed -i '/^#\?GENIEACS_UI_JWT_SECRET=/d' /opt/genieacs/genieacs.env
    echo "GENIEACS_UI_JWT_SECRET=${JWT_SECRET}" >> /opt/genieacs/genieacs.env
  fi
  chown genieacs:genieacs /opt/genieacs/ext /var/log/genieacs
}
t_tema() {
  # Tema modern UI resmi (murni tampilan — theme/apply-theme.sh).
  # Bila gagal, instalasi TETAP lanjut dengan UI bawaan.
  bash "$REPO_DIR/theme/apply-theme.sh" || echo "PERINGATAN: tema gagal dipasang — UI tetap bawaan GenieACS, instalasi dilanjutkan."
}
t_systemd() {
  cp "$SCRIPT_DIR/systemd/"*.service /etc/systemd/system/
  systemctl daemon-reload
  for s in cwmp nbi fs ui; do systemctl enable --now genieacs-$s; done
}
t_firewall() {
  ufw allow "${PORT_CWMP}/tcp" comment 'GenieACS CWMP (ACS-Pro)' || true
}
t_import() {
  if [[ "${GENIEACS_SKIP_IMPORT:-0}" == "1" ]]; then
    echo "Impor konfigurasi dilewati (GENIEACS_SKIP_IMPORT=1)."
    return 0
  fi
  # Tunggu MongoDB siap
  for i in $(seq 1 30); do mongosh --quiet --eval 'db.runCommand({ping:1})' >/dev/null 2>&1 && break || sleep 1; done
  bash "$SCRIPT_DIR/import-config.sh"
}

echo "Memasang ACS-Pro (GenieACS + konfigurasi mode manual)..."
langkah "Menyiapkan alat dasar"        10 t_alat
langkah "Memasang Node.js 20"          25 t_node
langkah "Memasang MongoDB 7.0"         50 t_mongo
langkah "Memasang GenieACS"            70 t_genieacs
langkah "Menyiapkan user & environment" 76 t_env
langkah "Memasang tema ACS-Pro"        80 t_tema
langkah "Mengaktifkan layanan"         86 t_systemd
langkah "Mengatur firewall"            88 t_firewall
echo "    Impor konfigurasi dapat dilewati dengan: GENIEACS_SKIP_IMPORT=1"
langkah "Mengimpor konfigurasi ACS-Pro" 100 t_import

echo
echo "ACS-Pro selesai terpasang (100%). Cek status:  systemctl status genieacs-cwmp genieacs-nbi genieacs-fs genieacs-ui"
echo "Port layanan       : UI ${PORT_UI} - CWMP ${PORT_CWMP} - FS ${PORT_FS} - NBI ${PORT_NBI} (khusus localhost)"
if [[ -n "$CATATAN_PORT" ]]; then printf '%b' "$CATATAN_PORT"; fi
echo "UI resmi (ACS-Pro) : http://<IP-SERVER>:${PORT_UI}  (admin/admin — GANTI password setelah login pertama)"
echo "URL TR-069 utk ONT : http://<IP-SERVER>:${PORT_CWMP}  (samakan di profil TR-069 OLT Anda)"
echo "Kredensial TR-069 : /opt/genieacs/TR069-CREDENTIALS.txt (root saja)"
echo "Batasi akses UI dari IP admin Anda bila perlu:  ufw allow from <IP-ANDA> to any port ${PORT_UI} proto tcp"
echo "Log pemasangan    : $LOG_INSTAL"

