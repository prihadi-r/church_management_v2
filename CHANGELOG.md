# Changelog — Darash Church Management

Format mengikuti [Keep a Changelog](https://keepachangelog.com/id/1.1.0/).
Rilis dikirim sebagai image Docker; nomor versi mengikuti modul Odoo.

## [2.4.0] — 2026-12-12 (production release)

### Added
- **Menu Congregations** (`Church Management → Congregations`) membuka
  `res.partner` dengan list view bergaya gereja: tipe anggota, komsel, telepon,
  email, kota (kolom Pastor/Musician/Company opsional). Filter **Congregation /
  Pastors / Musicians** dan group-by **Member Type / Care Cell**; filter
  *Congregation* aktif otomatis dan bisa dilepas untuk menampilkan semua kontak.
- **Tab "Kegiatan Gereja"** pada form kontak: 7 sub-tab hanya-baca (Komsel, Misi,
  Sekolah Minggu sebagai siswa & guru, Ibadah & Event, Musisi, Sakramen, Doa)
  yang menarik data dari relasi yang sudah ada — **tanpa tabel baru**.
- **Lima smart button** di header form kontak (Komsel, Misi, Sekolah Minggu,
  Petugas Ibadah, Jadwal Musisi) dengan jumlah dan daftar terfilter. Tombol hanya
  muncul bila ada data dan hanya untuk grup Church Management.
- Dokumentasi: **README** (menu & tab) dan **USER_GUIDE 7.1–7.2** (cara pakai,
  tabel isi sub-tab, catatan grup akses).

### Changed
- Versi modul `18.0.2.4.0`; image dibangun ulang dengan Cython 3.0.11
  (62 modul Python → `.so`, tanpa `.py`/`.pyc`).
- `docs/USER_GUIDE.md` disinkronkan dengan sumber; panduan deployment mengacu
  image `2.4.0`.

### Upgrade
- Tidak ada perubahan skema database. Ganti image lalu jalankan
  `./scripts/upgrade.sh` (menjalankan `odoo -u church_management`) agar view,
  menu, dan label baru termuat.


## [2.3.0] — 2026-12-06 (production release)

### Added
- **Mobile API foundation.** Autentikasi API key (`X-Api-Key`, opsional
  `X-Database`), konteks eksekusi per request sehingga ACL dan record rule Odoo
  tetap berlaku, penolakan write untuk peran Read Only, envelope JSON
  `success`/`error`, serta user layanan `mobile_api`.
- Endpoint mobile: kalender (`/api/v1/mobile/calendar/...`), dashboard misi,
  master data misi, trip misi (termasuk pendaftaran), direktori misionaris &
  agency (avatar dengan ETag/304), dan dukungan misi.
- **Rilis produksi terkompilasi.** Seluruh modul Python dikompilasi menjadi
  native extension (`.so`, Cython 3.0.11). Image tidak mengandung `.py` modul
  maupun `.pyc`.
- **Docker Compose produksi** dengan PostgreSQL 16, healthcheck, volume
  terpisah, non-root user, dan konfigurasi yang dirender dari environment.
- **Toolkit operasional:** `setup.sh`, `init.sh`, `backup.sh`, `restore.sh`,
  `upgrade.sh`, `healthcheck.sh`, serta Makefile.
- **Mode demo** (image terpisah `2.3.0-demo`) dengan data contoh untuk sales
  demo: 56 jemaat, 5 kelas sekolah minggu, 200 baris absensi, 22 baptisan,
  12 pernikahan, 5 trip misi.

### Changed
- Rilis produksi tidak memuat data contoh transaksional (jemaat, baptisan,
  pernikahan, doa, trip, sekolah minggu). Master data tetap disertakan:
  14 tipe anggota, 10 tipe persembahan, 5 tipe sakramen, 7 peran musisi,
  6 bidang/tipe misi, 7 status komsel, 5 level kelas.
- Administrator yang menjalankan `init.sh` otomatis mendapat grup
  **Church Management → Full Access**.
- `scripts/init.sh` idempoten: instalasi dilewati jika modul sudah terpasang.
- **Lisensi diperjelas** — penggunaan non-komersial tetap gratis; penggunaan
  komersial dan setiap modifikasi kini memerlukan izin tertulis pemilik.

### Security
- Container berjalan sebagai user `odoo` (non-root).
- Database tidak dipublikasikan ke host; hanya jaringan internal Compose.
- Database manager (`list_db`) dimatikan; konfigurasi ditulis dengan umask 077.
- Secret dapat dibaca dari `*_FILE` (Docker secret) atau environment.
- `PYTHONDONTWRITEBYTECODE=1` — tidak ada `.pyc` yang ditulis saat runtime.

### Removed
- `migrations/` tidak disertakan dalam build terkompilasi (Odoo menjalankan
  migrasi dari file `.py`). Instalasi baru tidak memerlukannya; upgrade resmi
  ditangani `upgrade.sh` (Odoo `-u`) atau layanan implementasi.
- Dokumentasi markdown, screenshot, dan folder pengembangan tidak masuk image.

### Known limitations
- Image terikat pada `linux/amd64` dan Python 3.12 (base Odoo 18).
- Aplikasi Flutter belum disertakan; yang tersedia adalah API-nya.
- Tema homepage publik (`church_theme`) adalah modul terpisah, tidak termasuk
  dalam rilis ini.

---

## [2.3.0] — 2026-11-21 (modul, riwayat upstream)
Lihat `README.md` bagian *Version History* untuk riwayat 2.3.0, 2.2.0, 2.1.0,
2.0.0, 1.2.0, dan 1.1.x dari repositori asal.
