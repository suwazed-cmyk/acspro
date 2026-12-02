/*
 * ACSPro UI — Language pack / Paket bahasa (v1.3.0)
 * ---------------------------------------------------------------------------
 * Default language: English. The user's choice is saved in the browser
 * (localStorage "acspro.lang") and can be changed from the account menu.
 *
 * Hanya English dan Bahasa Indonesia (sistem desain Gerbangku).
 *
 * ADD A LANGUAGE / TAMBAH BAHASA:
 *   1. Copy one block below (e.g. "id"), give it a new code ("vi", "th", ...)
 *      and a display name.
 *   2. Translate the values on the right. Keys on the left are the English
 *      text and must not be changed. {n}, {a}, {b}, {what} are placeholders.
 *   3. Missing keys automatically fall back to English.
 * ---------------------------------------------------------------------------
 */
(function () {
  "use strict";
  var LANGS = {
    en: {
      name: "English",
      // label kategori dari config (Bahasa Indonesia) -> English
      dict: {
        "Bagus": "Good",
        "Waspada": "Warning",
        "Buruk": "Bad",
        "Panas": "Hot",
        "Hangat": "Warm"
      }
    },

    id: {
      name: "Bahasa Indonesia",
      dict: {
        // navigasi & akun
        "Overview": "Overview",
        "Devices": "Perangkat",
        "Faults": "Fault",
        "Settings": "Pengaturan",
        "Automation": "Otomasi",
        "System": "Sistem",
        "Access": "Akses",
        "When provisions are run": "Aturan kapan provision dijalankan",
        "Device configuration scripts": "Script konfigurasi perangkat",
        "Derived parameters (RX, SN, etc.)": "Parameter turunan (RX, SN, dll)",
        "Firmware & config files": "Firmware & file konfigurasi",
        "UI layout, table columns, charts": "Tampilan UI, kolom tabel, chart",
        "Panel login accounts": "Akun login panel",
        "Permissions per role": "Hak akses per peran",
        "Signed in as": "Masuk sebagai",
        "Change password": "Ganti password",
        "Log out": "Keluar",
        "Log in": "Masuk",
        "Language": "Bahasa",
        "Toggle navigation menu": "Buka/tutup menu navigasi",
        "Username": "Username",
        "Password": "Password",
        "Current password": "Password saat ini",
        "New password": "Password baru",
        "Confirm new password": "Ulangi password baru",
        // judul halaman
        "Device list": "Daftar Perangkat",
        "Fault list": "Daftar Fault",
        "Preset list": "Daftar Preset",
        "Provision list": "Daftar Provision",
        "Virtual parameter list": "Daftar Virtual Parameter",
        "File list": "Daftar File",
        "Config list": "Daftar Config",
        "Permission list": "Daftar Permission",
        "User list": "Daftar User",
        // toolbar & filter
        "Search SN, PPPoE ID, SSID, IP, MAC…": "Cari SN, ID PPPoE, SSID, IP, MAC…",
        "Search": "Cari",
        "Reset": "Reset",
        "All statuses": "Semua Status",
        "All brands": "Semua Merek",
        "Filter": "Filter",
        "Quick filter": "Filter cepat",
        "Type": "Jenis",
        "Custom": "Kustom",
        "All": "Semua",
        "Offline": "Offline",
        "Online": "Online",
        "RX warning": "RX Waspada",
        "Temp ≥ 50°C": "Suhu ≥ 50°C",
        "Identified": "Teridentifikasi",
        "Session Terminated": "Session Terminated",
        "Too Many Commits": "Too Many Commits",
        // aksi
        "Select devices for actions": "Pilih perangkat untuk aksi",
        "{n} devices selected": "{n} perangkat terpilih",
        "Reboot": "Reboot",
        "Factory reset": "Reset pabrik",
        "Push file": "Kirim file",
        "Delete": "Hapus",
        "Add tag": "Tambah tag",
        "Remove tag": "Hapus tag",
        "New": "Tambah",
        "Save": "Simpan",
        "View": "Lihat",
        "Cancel": "Batal",
        "Summon": "Summon",
        "Tag to add to {n} devices:": "Tag yang akan ditambahkan ke {n} perangkat:",
        "Tag to remove from {n} devices:": "Tag yang akan dihapus dari {n} perangkat:",
        "Delete {n} devices? This cannot be undone.": "Hapus {n} perangkat? Tindakan ini tidak bisa dibatalkan.",
        "Delete this device? This cannot be undone.": "Hapus perangkat ini? Tindakan ini tidak bisa dibatalkan.",
        "Delete {n} {what}? This cannot be undone.": "Hapus {n} {what}? Tindakan ini tidak bisa dibatalkan.",
        "faults": "fault", "presets": "preset", "provisions": "provision", "virtual parameters": "virtual parameter",
        "files": "file", "config": "config", "permissions": "permission", "users": "user",
        // tabel
        "Showing {a} of {b}": "Menampilkan {a} dari {b}",
        "Showing {a}": "Menampilkan {a}",
        "Load more": "Muat lagi",
        "Load the next records": "Muat data berikutnya",
        "Download CSV": "Unduh CSV",
        "No records": "Tidak ada data",
        "Copy SN": "Salin SN",
        "Last inform": "Last inform",
        // quick view
        "Model": "Tipe",
        "Brand": "Merek",
        "PPPoE ID": "ID PPPoE",
        "Clients": "Client",
        "Temp": "Suhu",
        "Uptime": "Uptime",
        "PPPoE IP": "IP PPPoE",
        "TR-069 IP": "IP TR-069",
        "Last Inform": "Last Inform",
        "Close": "Tutup",
        "Open device page": "Buka Halaman Perangkat",
        // detail perangkat
        "Summary": "Ringkasan",
        "All parameters": "Semua Parameter",
        "Changes saved and will be sent to the device": "Perubahan disimpan & akan dikirim ke perangkat",
        "Save & send to device": "Simpan & kirim ke perangkat",
        // config
        "UI · Devices page (index)": "UI · Halaman Devices (index)",
        "UI · Device page (device)": "UI · Halaman Perangkat (device)",
        "UI · Other": "UI · Lainnya",
        "Other": "Lainnya",
        // overview
        "Total": "Total",
        "ONT CWMP connectivity": "Konektivitas CWMP ONT",
        "Total: {n} ONT": "Total: {n} ONT",
        "Check {n} offline →": "Cek {n} Offline →",
        "All devices online": "Semua perangkat online",
        "Fiber interface distribution": "Distribusi Interface Fiber",
        "Interface: {n}": "Interface: {n}",
        "OLT Fiber Optic": "OLT Fiber Optic",
        "Received power quality": "Kualitas Redaman Terima",
        "{n} warning": "{n} Waspada",
        "All good": "Semua Bagus",
        "RX sensors: {n}": "Sensor RX: {n}",
        "View warnings →": "Lihat Waspada →",
        "Signal quality good": "Kualitas sinyal baik",
        "ONT vendor & OUI": "Vendor & OUI ONT",
        "Devices: {n}": "Perangkat: {n}",
        "Multi-Vendor ACS": "Multi-Vendor ACS",
        "Connection time trend": "Tren Waktu Terhubung",
        "+{n} new": "+{n} Baru",
        "Registrations: {n}": "Registrasi: {n}",
        "Registration history": "Riwayat registrasi",
        "Thermal gauge": "Radial Gauge Termal",
        "Temperature normal": "Suhu Normal",
        "Temperature sensors: {n}": "Sensor Suhu: {n}",
        "Check ≥ 60°C ({n}) →": "Cek ≥ 60°C ({n}) →",
        "Temperature within safe range": "Suhu dalam batas aman",
        // v2.7.0: Overview
        "just now": "baru saja",
        "{n} min ago": "{n} menit lalu",
        "{n} h ago": "{n} jam lalu",
        "{n} days ago": "{n} hari lalu",
        "View →": "Lihat →",
        "No data": "Tidak ada data",
        "+{n} this week": "+{n} minggu ini",
        "{p}% connected": "{p}% terhubung",
        "{n} > 24 h": "{n} > 24 jam",
        "RX bad": "RX Buruk",
        "Temp ≥ 60°C": "Suhu ≥ 60°C",
        "{p}% of sensors": "{p}% dari sensor",
        "Active faults": "Fault aktif",
        "none": "tidak ada",
        "Connection status": "Status koneksi",
        "Based on the last CWMP inform": "Berdasarkan last inform CWMP",
        "{p}% online": "{p}% online",
        "Offline (new)": "Offline baru",
        "Offline (long)": "Offline lama",
        "{n} ONT": "{n} ONT",
        "View offline →": "Lihat offline →",
        "Optical RX power category": "Kualitas daya optik terima",
        "{n} to check": "{n} perlu dicek",
        "{n} sensors": "{n} sensor",
        "Current device temperature": "Suhu perangkat saat ini",
        "View hot →": "Lihat panas →",
        "Loading…": "Memuat…",
        "Others": "Lainnya",
        "{n} models": "{n} model",
        "Today": "Hari ini",
        "2–7 days": "2–7 hari",
        "8–30 days": "8–30 hari",
        "Sorted by count": "Diurutkan dari yang terbanyak",
        "{a} models · {b} vendors": "{a} model · {b} vendor",
        "View all →": "Lihat semua →",
        "New registrations": "Registrasi baru",
        "+{n} / 30 days": "+{n} / 30 hari",
        "Non-overlapping periods": "Periode tidak tumpang tindih",
        "PON type": "Jenis PON",
        "Fiber interface technology": "Teknologi interface fiber",
        "{n} interfaces": "{n} interface",
        "No offline devices": "Tidak ada perangkat offline",
        "Status": "Status",
        "Category": "Kategori",
        "Bad": "Buruk",
        "Warning": "Waspada",
        "Click a row to open the device": "Klik baris untuk membuka perangkat",
        "Latest offline": "Offline terbaru",
        "Most recently disconnected first": "Urut dari yang paling baru putus",
        "Worst RX": "RX terburuk",
        "Lowest received power first": "Urut dari daya terima paling rendah",
        "View all offline →": "Lihat semua offline →",
        "View all RX warnings →": "Lihat semua RX waspada →",
        "Updated": "Diperbarui",
        "Refresh": "Muat ulang",
        "Network health": "Kesehatan jaringan",
        "Composition": "Komposisi",
        "Needs attention": "Perlu ditangani",
        "Hot": "Panas",
        "Good": "Bagus",
        // v2.7.1
        "Devices per manufacturer": "Jumlah perangkat per merek",
        "{n} brands": "{n} merek",
        "Network": "Jaringan",
        // v1.1.1: ONT -> Perangkat
        "Total devices": "Total Perangkat",
        "Device brands": "Merek Perangkat",
        "Device models": "Model Perangkat",
        "Device temperature": "Suhu Perangkat",
        "Devices connected for the first time": "Perangkat yang pertama kali terhubung",
        "Overall condition of all managed devices": "Kondisi seluruh perangkat yang dikelola",
        "SN": "SN"
      }
    }
  };

  var STORE_KEY = "acspro.lang", DEFAULT_LANG = "en", code = null;
  try { code = window.localStorage.getItem(STORE_KEY); } catch (e) { /* storage disabled */ }
  if (!code || !LANGS[code]) code = DEFAULT_LANG;
  var dict = LANGS[code].dict || {};
  var has = Object.prototype.hasOwnProperty;

  window.ACSPRO_I18N = {
    lang: code,
    languages: Object.keys(LANGS).map(function (k) { return { code: k, name: LANGS[k].name }; })
  };
  window.__t = function (key, vars) {
    var s = has.call(dict, key) ? dict[key] : key;
    if (vars) s = String(s).replace(/\{(\w+)\}/g, function (m, n) { return vars[n] != null ? vars[n] : m; });
    return s;
  };
  window.__setLang = function (c) {
    try { window.localStorage.setItem(STORE_KEY, c); } catch (e) { /* ignore */ }
    window.location.reload();
  };

  document.documentElement.lang = code;
  // teks untuk CSS (::before)
  var st = document.documentElement.style;
  st.setProperty("--acs-t-select", JSON.stringify(window.__t("Select devices for actions")));
  st.setProperty("--acs-t-quick", JSON.stringify(window.__t("Quick filter")));
})();
