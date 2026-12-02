# Catatan perubahan ACS-Pro

## 1.3.2
- Tombol muat ulang pindah ke header (ikon, seperti NOC Monitor dan VPS Guard); di Overview menekan Refresh bawaan, di halaman lain memuat ulang halaman
- "Diperbarui …" di Overview tampil sebagai lencana dengan titik hijau, seperti NOC Monitor

## 1.3.1
- Navbar disamakan dengan NOC Monitor: menu berupa tab setinggi bilah atas dengan garis biru 3 px di bawah menu aktif
- Judul halaman "ikon rumah › nama halaman" (ada tanda ›) dan ukuran 20 px seperti NOC Monitor
- Kartu ringkasan tanpa garis warna di tepi kiri; warna cukup di angka

## 1.3.0
- Tampilan diselaraskan dengan web Gerbangku: menu tetap di bilah atas (data selebar layar), judul halaman dengan ikon rumah tanpa subjudul, penanda menu aktif biru, copyright di kaki halaman
- Tampilan desktop 1280 px di layar apa pun: halaman diperkecil otomatis pas selebar layar, tanpa scroll ke samping
- Pilihan bahasa hanya English dan Bahasa Indonesia (bawaan English)
- Lapisan tambahan `acspro-gk.css` dan `acspro-gk.js`; bundle UI ACS-Pro tidak diubah

## 1.2.2
- Perbaikan: layanan GenieACS tidak lagi diarahkan ke /usr/bin/genieacs-* yang tidak ada. Saat pasang/perbarui, ExecStart mengikuti biner yang sebenarnya (build patch IP virtual bila terpasang, selain itu lokasi npm global)
- `tools/virtual-ip.sh rollback` menolak bila biner GenieACS npm tidak ditemukan, alih-alih menulis path yang salah

## 1.2.1
- Daftar perangkat: kolom Status ganda dihapus (UI ACS-Pro sudah punya kolom Status sendiri); susunan kolom kembali sesuai rancangan, termasuk tampilan di HP
- SN ONT dan RX yang kosong tampil "—", tanpa pil abu-abu kosong

## 1.2.0
- Tampilan UI ACS-Pro (bundle UI, paket bahasa Inggris/Indonesia, ikon) ikut terpasang lewat `ui/apply-ui.sh`, di atas GenieACS ber-patch IP virtual maupun paket npm
- Endpoint `tasks-persistent` untuk tombol aksi UI ACS-Pro: task masuk antrean dan Summon dipicu di latar
- UI terpasang ulang otomatis setiap GenieACS dibangun ulang (`tools/virtual-ip.sh build`/`rollback`)

## 1.1.1
- Tidak bisa dipasang bersamaan dengan ACS TR-069 di VPS yang sama

## 1.1.0
- Patch IP virtual (NETMAP) ikut terpasang: Summon ke ONT di belakang MikroTik dengan NETMAP bekerja; nonaktif sampai rentang diisi (`tools/virtual-ip.sh`)
- Mode add-on untuk panel Gerbangku (`install.sh --addon`): UI hanya lewat panel, port CWMP tidak dibuka ke internet, rentang IP virtual diatur panel
- Node.js yang sudah ada (20 ke atas, misalnya milik panel) dipakai, tidak dipasang ulang
