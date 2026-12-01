# Catatan perubahan ACS-Pro

## 1.1.1
- Tidak bisa dipasang bersamaan dengan ACS TR-069 (GenieACS asli) di VPS yang sama

## 1.1.0
- Patch IP virtual (NETMAP) ikut terpasang: Summon ke ONT di belakang MikroTik dengan NETMAP bekerja; nonaktif sampai rentang diisi (`tools/virtual-ip.sh`)
- Mode add-on untuk panel Gerbangku (`install.sh --addon`): UI hanya lewat panel, port CWMP tidak dibuka ke internet, rentang IP virtual diatur panel
- Node.js yang sudah ada (20 ke atas, misalnya milik panel) dipakai, tidak dipasang ulang
