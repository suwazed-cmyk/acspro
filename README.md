# acspro — GenieACS Indonesia: Parameter Lengkap, Provision & Instalasi Satu Perintah

Panduan praktis menjalankan **GenieACS** (ACS / Auto Configuration Server untuk TR-069 / CWMP)
untuk ISP FTTH Indonesia dengan ONT/ONU **campuran merek** (ZTE, Huawei, FiberHome, dll.),
lengkap dengan daftar parameter, provision siap pakai, preset, dan virtual parameter.

> Prinsip repo ini: **tidak ada satu template parameter untuk semua ONT.**
> Parameter mengikuti (1) model data ONT — TR-098 vs TR-181, (2) merek/model ONT,
> dan (3) Serial Number (SN) pemiliknya. Semua pola itu ada di repo ini.

## Isi repo

| Berkas | Isi |
|---|---|
| [docs/01-instalasi-genieacs.md](docs/01-instalasi-genieacs.md) | Instalasi GenieACS di Ubuntu/Debian VPS (Node.js, MongoDB, systemd, firewall) mengikuti panduan resmi GenieACS |
| [docs/02-parameter-lengkap.md](docs/02-parameter-lengkap.md) | Daftar parameter lengkap TR-098 & TR-181: identitas, TR-069, WAN/PPPoE, WiFi, LAN/DHCP, optik, remote |
| [docs/05-campuran-merek.md](docs/05-campuran-merek.md) | Strategi provision 3 lapis untuk ONT campuran merek + tabel indeks WiFi per merek |
| [docs/06-auto-per-merek-dan-sn.md](docs/06-auto-per-merek-dan-sn.md) | Provision auto-deteksi merek + konfigurasi per SN pelanggan via Tags & NBI API |
| [provisions/](provisions/) | Skrip provision siap tempel ke GenieACS (Admin → Provisions) |
| [virtual-parameters/](virtual-parameters/) | Virtual parameter siap tempel (Admin → Virtual Parameters) |
| [presets/presets.md](presets/presets.md) | Tabel preset yang direkomendasikan |
| [install/](install/) | Skrip installer otomatis + contoh `genieacs.env` + unit systemd |
| [install.sh](install.sh) | **Installer satu perintah** di root repo (lihat Instalasi di bawah) |
| [offline/](offline/) | Pembuat & pemasang paket offline GenieACS v1.2.16 (mirror/source + aplikasi siap jalan) |
| [docs/09-mirror-dan-offline.md](docs/09-mirror-dan-offline.md) | Strategi mirror & cadangan offline GenieACS |
| [docs/10-ui-resmi-kolom-filter.md](docs/10-ui-resmi-kolom-filter.md) | Kustomisasi aman UI resmi: kolom & filter halaman Devices |
| [docs/11-basis-gacs-tanpa-autoconfig.md](docs/11-basis-gacs-tanpa-autoconfig.md) | Basis parameter GACS tanpa autoconfig: yang diambil & yang dibuang |

## Instalasi — cukup SATU perintah, dengan progress bar

Di VPS Ubuntu 22.04/24.04 atau Debian 12 (login sebagai root / pakai sudo).

**Sebelum memulai (disarankan):** segarkan dulu paket sistem — installer
sendiri tetap menjalankan `apt update` pada tahap awalnya, langkah ini
memastikan basis VPS mutakhir sebelum GenieACS dipasang:

```bash
sudo apt update && sudo apt upgrade -y
```

Opsional — bersih-bersih paket yatim yang sudah tidak terpakai setelah
upgrade:

```bash
sudo apt autoremove -y
```

Bila upgrade membawa kernel baru, `sudo reboot` sekali, lalu jalankan
satu baris ini:

```bash
curl -fsSL https://raw.githubusercontent.com/suwazed-cmyk/acspro/main/install.sh | sudo bash
```

Pemasangan berjalan otomatis dengan progress bar 0–100% per tahap, tanpa
pertanyaan apa pun, dan berhenti di instalasi ACS-Pro:

1. Repo ter-clone ke `/opt/acspro`; Node.js (20 ke atas) + MongoDB 7.0 + GenieACS
   ber-patch IP virtual (nonaktif bawaan) terpasang dan berjalan sebagai service systemd.
2. Konfigurasi **mode final** ter-import otomatis: provision `tr069-only`,
   preset bootstrap + readonly, 3 virtual parameter. Kredensial TR-069
   bawaan **admin/admin**, tersimpan di `/opt/genieacs/TR069-CREDENTIALS.txt`
   (hanya root) — **ganti setelah instalasi** (lihat docs/08).
3. UI resmi GenieACS langsung terisi konfigurasi lengkap berbasis paket
   komunitas **GACS** (kolom Devices incl. RX power & suhu, filter, halaman
   device & overview) — **tanpa autoconfig GACS**: provision/preset tetap
   mode final repo ini. Lihat [docs/11](docs/11-basis-gacs-tanpa-autoconfig.md).

Setelah selesai:

| Layanan | Alamat | Kredensial |
|---|---|---|
| UI resmi GenieACS | `http://<IP-SERVER>:2121` | `admin` / `admin` — **ganti setelah login pertama** |
| CWMP (untuk ONT) | `http://<IP-SERVER>:2123` | lihat `TR069-CREDENTIALS.txt` |

**Panel modern tidak termasuk repo ini** — panel dikembangkan sebagai
proyek terpisah. Repo ini berhenti di instalasi ACS-Pro (GenieACS +
konfigurasi mode final).

**Cadangan mirror & offline:** GenieACS itu self-hosted dan open source
(AGPL-3.0) — server yang sudah terpasang tidak bergantung ke proyek
aslinya. Untuk memasang di VPS baru walau upstream hilang, buat paket
offline dengan `offline/make-offline-bundle.sh` — lihat
[docs/09](docs/09-mirror-dan-offline.md).

Alternatif: clone manual lalu `sudo bash install/install.sh` memberi hasil
yang sama (lewati import konfigurasi dengan `GENIEACS_SKIP_IMPORT=1`).
Panduan langkah demi langkah ada di
[docs/01-instalasi-genieacs.md](docs/01-instalasi-genieacs.md).

Setelah selesai, GenieACS UI dapat dibuka di `http://<IP-SERVER>:2121`
(login awal `admin` / `admin` — **wajib ganti password setelah login pertama**).

Port yang dipakai:

| Port | Layanan | Akses |
|---|---|---|
| 2123 | CWMP (ONT ↔ ACS) | Publik (dari jaringan ONT) |
| 2122 | NBI API | Hanya localhost |
| 2124 | File Server (firmware) | Terbatas |
| 2121 | Web UI | Hanya admin (VPN/IP whitelist) |

## Patch IP virtual (NETMAP) — GenieACS yang dimodifikasi

ACS-Pro memasang **GenieACS yang dimodifikasi**: GenieACS v1.2.16 resmi dibangun ulang dari source
dengan satu tambahan kecil, `tools/virtual-ip.sh` (seluruh isi patch ada di berkas itu, sesuai AGPL-3.0).

Gunanya: bila ONT berada di belakang MikroTik yang memakai **NETMAP** (subnet LAN semua lokasi sama,
tiap lokasi diterjemahkan ke IP virtual sendiri), ONT melapor ke ACS dengan IP virtual, tetapi alamat
Summon (`ConnectionRequestURL`) yang dikirim ONT masih berisi IP aslinya. GenieACS asli memakai IP asli
itu sehingga **Summon gagal**. Patch ini mengganti host alamat Summon dengan IP pengirim, khusus untuk
IP pengirim di rentang yang Anda tentukan.

**Bawaannya NONAKTIF** — tanpa rentang, perilakunya sama persis dengan GenieACS asli.

```bash
bash /opt/acspro/tools/virtual-ip.sh status                # cek
bash /opt/acspro/tools/virtual-ip.sh set 10.20.0.0/16      # aktifkan untuk rentang IP virtual Anda
bash /opt/acspro/tools/virtual-ip.sh off                   # nonaktifkan
bash /opt/acspro/tools/virtual-ip.sh rollback              # kembali ke GenieACS asli (npm)
```

Bila patch gagal dibangun saat pemasangan, ACS-Pro tetap berjalan dengan GenieACS asli.

Ingin GenieACS dengan UI bawaan (tanpa tema)? Pakai [ACS TR-069](https://github.com/suwazed-cmyk/acs-tr069): GenieACS asli dengan patch IP virtual yang sama.
ACS-Pro dan ACS TR-069 tidak bisa dipasang bersamaan di VPS yang sama.

## Tampilan UI ACS-Pro

Folder `ui/` berisi tampilan UI ACS-Pro untuk GenieACS 1.2.16: bundle UI (`app-ACSP2720.js/.css`),
paket bahasa Inggris/Indonesia (`acspro-i18n.js`, dipilih dari menu akun), ikon, dan favicon.
`ui/apply-ui.sh` memasangnya di atas GenieACS (ber-patch IP virtual atau paket npm):

- menyalin berkas UI ke folder `public` GenieACS;
- mengarahkan server UI ke bundle ACS-Pro, mengganti judul/ikon halaman, dan menambah endpoint
  `POST /api/devices/:id/tasks-persistent` (task masuk antrean dan Summon dipicu di latar, tanpa
  menunggu ONT; dipakai tombol aksi di UI ACS-Pro).

Semua alamat aset relatif, sehingga UI juga jalan di bawah path panel (misalnya `/acs/` di Gerbangku).
`install.sh` dan `tools/virtual-ip.sh build` memanggilnya otomatis. Manual:

```
sudo bash ui/apply-ui.sh            # pasang
sudo bash ui/apply-ui.sh --restore  # kembali ke UI bawaan GenieACS
```

## Sebagai aplikasi panel Gerbangku

Di [Gerbangku](https://github.com/suwazed-cmyk/gerbangku), ACS-Pro dipasang dari menu **Aplikasi**
(panel menjalankan `install.sh --addon`). Bedanya dengan pemasangan mandiri:

- UI GenieACS dibuka lewat panel dan cukup login di panel;
- ONT menghubungi CWMP lewat VPN panel, jadi port CWMP tidak dibuka ke internet;
- rentang IP virtual untuk patch diisi otomatis oleh panel mengikuti router.

`install.sh` mandiri berhenti bila panel Gerbangku terdeteksi di VPS yang sama (pasang dari menu
Aplikasi), kecuali dijalankan dengan `--paksa-mandiri`.

## Mode yang dipakai repo ini (default)

**Mode manual dengan pengecualian TR-069** — lihat SOP lengkapnya di
[docs/08-sop-mode-final.md](docs/08-sop-mode-final.md):

- Teknisi di ONT hanya mengisi **URL TR-069** (+ Enable TR069 & Inform).
- Setelah inform pertama, provision `tr069-only` mengisi sisa kolom TR-069 saja:
  username/password ACS, connection request username/password, inform interval.
- Setting lain (PPPoE, WiFi, LAN) **tidak otomatis** — hanya berubah bila admin
  mengeditnya manual di GenieACS. Provision `readonly-refresh` hanya membaca.
- File provision mode otomatis (`universal.js`, `auto-brand.js`) disimpan sebagai
  referensi/opsional dan **tidak dipasang** pada mode default ini.

## Urutan pakai setelah instalasi

1. Colok 1 ONT uji per model → pastikan inform masuk dan Device ID (berisi SN) muncul.
2. Buka tab Parameters ONT itu → verifikasi akar (`InternetGatewayDevice`/`Device`) dan indeks WAN/WLAN.
3. Tambahkan Virtual Parameters dari folder `virtual-parameters/`.
4. Tambahkan Provisions dari folder `provisions/` — mulai dari `universal`, lalu `auto-brand`.
5. Tambahkan Presets sesuai `presets/presets.md`.
6. Catat pemetaan SN → PPPoE/SSID pelanggan, pasang via Tags (lihat docs/06).
7. Rollout per batch ±20 ONT per model, pantau Admin → Faults.

## Catatan

- Dokumentasi parameter di repo ini adalah rangkuman standar TR-098/TR-181 dan pola
  lapangan ONT yang umum di Indonesia; indeks per merek tetap wajib diverifikasi
  pada firmware ONT yang Anda pakai.
- GenieACS adalah perangkat lunak open source (AGPL-3.0) dari proyek
  [GenieACS](https://github.com/genieacs/genieacs) — repo ini hanya berisi panduan,
  parameter, dan skrip provision, bukan GenieACS itu sendiri.
- Referensi resmi: https://docs.genieacs.com/en/latest/installation-guide.html
