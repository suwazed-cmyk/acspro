# Catatan perubahan ACS-Pro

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
