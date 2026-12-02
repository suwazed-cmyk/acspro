#!/usr/bin/env bash
# Pasang / pulihkan tampilan UI ACS-Pro di atas GenieACS 1.2.16.
#
# Isi folder ui/public: bundle UI ACS-Pro (app-ACSP2720.js/.css), paket bahasa
# (acspro-i18n.js), ikon & favicon, serta berkas pendukung GenieACS 1.2.16 yang
# dipakai bundle itu. Skrip ini:
#   1. menyalin berkas tersebut ke <genieacs>/public,
#   2. mengarahkan server UI (bin/genieacs-ui) ke bundle ACS-Pro dan mengganti
#      kepala halaman (judul ACSPro, favicon, paket bahasa).
# Semua alamat aset relatif, jadi UI tetap jalan di bawah path panel (mis. /acs/).
#
# Target otomatis: /opt/genieacs-app bila GenieACS ber-patch IP virtual dipakai
# (tools/virtual-ip.sh), selain itu paket npm global. Aman dijalankan berulang.
#
# Pakai:   sudo bash ui/apply-ui.sh             (pasang)
#          sudo bash ui/apply-ui.sh --restore   (kembali ke UI bawaan GenieACS)
#          sudo bash ui/apply-ui.sh --dir <folder genieacs>   (target manual)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/public"
UI_JS="app-ACSP2720.js"
UI_CSS="app-ACSP2720.css"
UI_ICON="favicon-acsp2720.png"
MARK="acspro-i18n.js"

MODE="apply"
PKG_DIR=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --restore) MODE="restore" ;;
    --dir) PKG_DIR="$2"; shift ;;
  esac
  shift
done

if [[ -z "$PKG_DIR" ]]; then
  if [[ $EUID -ne 0 ]]; then echo "Jalankan sebagai root (sudo)."; exit 1; fi
  if grep -q '^ExecStart=.*/opt/genieacs-app/' /etc/systemd/system/genieacs-ui.service 2>/dev/null && [[ -d /opt/genieacs-app/public ]]; then
    PKG_DIR=/opt/genieacs-app
  else
    PKG_DIR="$(npm root -g)/genieacs"
  fi
fi
BIN="$PKG_DIR/bin/genieacs-ui"
ORIG="$BIN.acspro-orig"
if [[ ! -f "$BIN" || ! -d "$PKG_DIR/public" ]]; then
  echo "GenieACS tidak ditemukan di $PKG_DIR — UI ACS-Pro dilewati."
  exit 1
fi

if [[ "$MODE" == "restore" ]]; then
  if [[ -f "$ORIG" ]]; then
    cp "$ORIG" "$BIN"
    echo "UI dikembalikan ke bawaan GenieACS ($PKG_DIR)."
  else
    echo "UI ACS-Pro belum pernah dipasang di $PKG_DIR."
  fi
  [[ -z "${UI_NO_RESTART:-}" ]] && systemctl restart genieacs-ui 2>/dev/null || true
  exit 0
fi

ver="$(node -e 'console.log(require(process.argv[1]).version)' "$PKG_DIR/package.json" 2>/dev/null || echo "?")"
case "$ver" in
  1.2.16*) ;;
  *) echo "PERINGATAN: UI ACS-Pro dibuat untuk GenieACS 1.2.16, terpasang $ver. Tetap dipasang." ;;
esac

# Cadangan server UI asli (sekali, sebelum diubah)
grep -q "$MARK" "$BIN" || cp "$BIN" "$ORIG"
cp "$SRC"/* "$PKG_DIR/public/"

python3 - "$ORIG" "$BIN" "$UI_JS" "$UI_CSS" "$UI_ICON" <<'PY'
import re, sys
orig, out, js, css, icon = sys.argv[1:6]
s = open(orig, encoding="utf-8").read()
n = 0
def sub(pat, rep, text, count=1):
    global n
    t, k = re.subn(pat, rep, text, count=count)
    n += k
    return t
# Nama aset bundle (diisi build GenieACS sebagai konstanta string)
s = sub(r'="favicon-[0-9a-f]+\.png"', '="%s"' % icon, s)
s = sub(r'="app-[A-Z0-9]+\.css"', '="%s"' % css, s)
s = sub(r'="app-[A-Z0-9]+\.js"', '="%s"' % js, s)
# Kepala halaman
s = sub(r'(?:<meta charset="utf-8">\s*)?<title>GenieACS</title>',
        '<meta charset="utf-8">\n      <meta name="viewport" content="width=1280">\n      <title>ACSPro</title>', s)
s = sub(r'(<link rel="shortcut icon" type="image/png" href="\$\{[A-Za-z_$][A-Za-z0-9_$]*\}" />)',
        r'\1\n      <link rel="icon" type="image/svg+xml" href="favicon-acsp2720.svg" />\n      <link rel="apple-touch-icon" href="apple-touch-icon-acsp2720.png" />', s)
s = sub(r'(<link rel="stylesheet" href="\$\{[A-Za-z_$][A-Za-z0-9_$]*\}">)',
        r'\1\n      <link rel="stylesheet" href="acspro-gk.css?v=1.3.2">'
        r'\n      <script src="acspro-gk.js?v=1.3.2"></script>'
        r'\n      <script src="acspro-i18n.js?v=1.3.0"></script>', s)
if n != 6:
    sys.exit("Struktur server UI tidak dikenali (%d/6 bagian cocok) — UI ACS-Pro tidak dipasang." % n)

# Endpoint POST /devices/:id/tasks-persistent (dipakai UI ACS-Pro): task disimpan ke antrean
# dan Summon dipicu di latar tanpa menunggu ONT menjawab; task tetap jalan saat inform berikutnya.
# Disusun dari nama fungsi rute /devices/:id/tasks bawaan build ini (hasil minify berbeda tiap build).
start = s.find('.post("/devices/:id/tasks",async e=>{')
end_mark = 'e.set("Connection-Request",p||"OK"),e.body=a});'
end = s.find(end_mark, start)
if start < 0 or end < 0:
    sys.exit("Rute tasks GenieACS tidak ditemukan — UI ACS-Pro tidak dipasang.")
route = s[start:end + len(end_mark)]
I = r"([\w$]+)"
def grab(pat, name):
    m = re.search(pat, route)
    if not m:
        sys.exit("Fungsi %s tidak ditemukan di rute tasks — UI ACS-Pro tidak dipasang." % name)
    return m.group(1)
R = re.search(I + r'\.post\("/devices/:id/tasks"', s[start - 40:start + 30]).group(1)
UNAUTH = grab(r"return " + I + r"\(n\),void\(e\.status=403\)", "log tolak")
AND = grab(r"let m=" + I + r'\(r\.getFilter\("devices",3\)', "filter")
QUERY = grab(r"\(await " + I + r'\("devices",m\)\.next\(\)\)', "query")
INSERT = grab(r"f=await " + I + r"\(f\)", "simpan task")
CONNREQ = grab(r"p=await " + I + r"\(t,o\);if\(p\|\|", "connection request")
LOGOK = grab(r'n\.tasks=a\.map\(m=>m\._id\)\.join\(","\),' + I + r'\(n\),e\.set\("Connection-Request"', "log")
persistent = (
    ';%(R)s.post("/devices/:id/tasks-persistent",async e=>{let t=e.params.id,r=e.state.authorizer,'
    'n={message:"Commit tasks (persistent)",context:e,deviceId:t,tasks:null};'
    'if(!r.hasAccess("devices",3))return %(UNAUTH)s(n),void(e.status=403);'
    'let s=%(AND)s(r.getFilter("devices",3),["=",["PARAM","DeviceID.ID"],t]),i=(await %(QUERY)s("devices",s).next()).value;'
    'if(!i)return void(e.status=404);let o=r.getValidator("devices",i);'
    'for(let u of e.request.body)if(!o("task",u))return %(UNAUTH)s(n),void(e.status=403);'
    'let a=e.request.body;for(let u of a)delete u._id,u.device=t;let l=await %(INSERT)s(a);'
    '%(CONNREQ)s(t,i).catch(()=>{}),n.tasks=l.map(u=>u._id).join(","),%(LOGOK)s(n),'
    'e.body=l.map(u=>({_id:u._id,status:"pending"}))})'
) % dict(R=R, UNAUTH=UNAUTH, AND=AND, QUERY=QUERY, INSERT=INSERT, CONNREQ=CONNREQ, LOGOK=LOGOK)
pos = end + len(end_mark)
s = s[:pos - 1] + persistent + s[pos - 1:]
open(out, "w", encoding="utf-8").write(s)
PY
echo "UI ACS-Pro terpasang di $PKG_DIR"
[[ -z "${UI_NO_RESTART:-}" ]] && systemctl restart genieacs-ui 2>/dev/null || true
