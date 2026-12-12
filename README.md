# ⛪ Darash — Church Management System (ChMS)

> **Your church, beautifully managed.**

**Darash** is a Church Management System built on **Odoo 18**. It brings
membership, worship scheduling, baptism & marriage registrations, Sunday school,
missions, prayer requests, and the public website into one application — so a
church office no longer runs on five spreadsheets and three WhatsApp groups.

This repository is the **v2 release channel**: it ships the product as a
**compiled Docker image** (no Python source in the image, no `.pyc`) together
with the deployment tooling and documentation. Python source files are
intentionally **not** committed here.

![Odoo](https://img.shields.io/badge/Odoo-18.0-714B67?style=for-the-badge&logo=odoo&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Ready-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Release](https://img.shields.io/badge/Release-2.4.0-success?style=for-the-badge)
![License](https://img.shields.io/badge/License-Custom%20%C2%B7%20Commercial%20%26%20changes%20need%20approval-orange?style=for-the-badge)

---

## 🚀 Rilis 2.4.0 — image terkompilasi

Rilis produksi dikirim sebagai image Docker multi-stage:

- seluruh modul Python Darash dikompilasi menjadi native extension (`.so`);
- **tidak ada file `.py` modul** di dalam image (hanya `__manifest__.py`, yang
  dibaca Odoo sebagai data);
- **tidak ada `.pyc`** — `PYTHONDONTWRITEBYTECODE=1`;
- berjalan sebagai user non-root, healthcheck `/web/health`;
- PostgreSQL tidak diekspos ke host, database manager dimatikan.

**Baru di 2.4.0:** menu **Congregations** (daftar jemaat dengan filter & group-by
khusus gereja) dan tab **Kegiatan Gereja** pada form kontak — ringkasan komsel,
misi, sekolah minggu, roster ibadah, jadwal musisi, sakramen, dan doa dalam satu
tempat, plus lima smart button berisi jumlah.

Instalasi tiga langkah:

```bash
docker load -i darash-church-management-2.4.0.tar.gz
tar xzf darash-church-management-2.4.0-deploy.tar.gz
cd darash-church-management-2.4.0 && ./scripts/setup.sh && ./scripts/init.sh
```

Panduan lengkap: **[DEPLOYMENT.md](DEPLOYMENT.md)**.

---

## 📸 Tangkapan layar

| Dashboard | Baptisan |
|-----------|----------|
| ![Dashboard](screenshots/dashboard.png) | ![Baptisan](screenshots/baptism-registrations.png) |

| Sekolah Minggu | Misi |
|----------------|------|
| ![Sekolah Minggu](screenshots/sunday-school-classes.png) | ![Misi](screenshots/mission-dashboard.png) |

| Kalender publik | Komsel |
|-----------------|--------|
| ![Kalender publik](screenshots/public-calendar.png) | ![Komsel](screenshots/care-cells.png) |

---

## ✨ Fitur

### 🏠 Dashboard
- Delapan dashlet grafik interaktif (Dashboards app Odoo): jemaat per tipe
  anggota, baptisan per bulan, pernikahan per bulan, permohonan doa per status,
  siswa & sesi sekolah minggu, absensi, dan komsel per status.
- Setiap kotak bisa diganti bar/line/pie, diubah measure-nya, dan difilter.
- Personal per pengguna: ubah layout, lipat kotak, tambah dashlet sendiri.

### 🧑‍🤝‍🧑 Jemaat & master data
- **Congregations** — menu khusus (`Church Management → Congregations`) yang membuka
  `res.partner` dengan daftar bergaya gereja (tipe anggota, komsel, telepon, email,
  kota), filter **Congregation / Pastors / Musicians**, dan group-by **Member Type /
  Care Cell**. Filter *Congregation* aktif otomatis; dilepas untuk melihat semua kontak.
- **Tab Kegiatan Gereja** di setiap form kontak — ringkasan hanya-baca atas apa yang
  diikuti jemaat: keanggotaan komsel, trip misi, sekolah minggu (siswa & guru), roster
  ibadah, jadwal musisi, baptis/pernikahan, dan permohonan doa, plus **lima smart
  button** berisi jumlah di header form.
- **Tipe anggota** (Simpatisan, Jemaat Tetap, Musisi, Pastur, …).
- **Komsel** (care cell) dengan peserta dan sesi.
- **Tipe persembahan**, **tipe sakramen**, **peran ibadah**, **peran musisi**.

### 🗓️ Operasional
- **Event roster** — penugasan petugas (peran + kontak) ke ibadah.
- **Jadwal musisi** — kalender dengan peran dan slot waktu.
- **Baptisan** — alur kanban + kalender (*Submit for Review → Approve → Done*),
  umur otomatis, pelayan (hanya tipe Pastur).
- **Pernikahan** — alur kanban + kalender dengan data mempelai.
- **Permohonan doa** — form publik `/church-pray`, backend kanban/kalender/
  list/pivot, sesi doa.
- **Kalender gereja** — satu kalender untuk event, musisi, baptisan,
  pernikahan, dan doa (cron harian).
- **Kalender publik** `/church-calendar` — hanya kegiatan terkonfirmasi, dengan
  filter tipe dan pengelompokan bulan/tipe.

### 📖 Sekolah Minggu
- **Kelas** per level (Toddler, Kindergarten, Primary, Teen, Youth) dengan
  ruang, jadwal, kapasitas, guru kepala, status.
- **Guru** — delegasi ke `res.partner` dengan peran per kelas.
- **Siswa** — delegasi ke `res.partner`, kode otomatis (`SS/2026/0001`), umur,
  kelas, wali, dan tingkat kehadiran.
- **Sesi & absensi** — Hadir / Terlambat / Izin / Sakit / Alpa, per siswa per
  sesi, dengan rekap otomatis.

### 🚀 Misi
- **Trip misi** — `_inherits` dari `event.event`, sehingga juga muncul di
  kalender gereja; kode otomatis `MT/2026/0001`.
- **Misionaris** — delegasi ke `res.partner`, dengan bidang, agency, status,
  target dan progres dukungan.
- **Peserta, dukungan misi, dashboard misi**, dan master data misi (tanpa
  selection field hard-coded).

### 📰 Berita & website
- Artikel, kategori, dan sumber berita dengan ingestion RSS (`feedparser`).
- Halaman publik **Christianity News**, kalender gereja, dan form doa.
- SEO homepage (title, meta description, keywords).

### 📱 Mobile API
- Endpoint JSON dengan autentikasi API key (`X-Api-Key`, opsional
  `X-Database`).
- Konteks eksekusi per request sehingga ACL & record rule Odoo tetap berlaku.
- Peran **Read Only** ditolak untuk `POST`/`PUT`/`PATCH`/`DELETE`.
- Envelope seragam `{"success": …}` / `{"error": …}`.
- Cakupan: kalender, dashboard misi, master data misi, trip, misionaris,
  agency, dan dukungan misi.

### 🔌 Integrasi
- Memperluas **Contacts** (`res.partner`), **CRM Leads** (`crm.lead`),
  **Events** (`event.event`), dan **Accounting Payments** (`account.payment`).
- Delegation inheritance (`_inherits`) dipakai untuk guru/siswa, misionaris,
  peserta, agency, dan trip misi.

---

## 🧱 Tech stack

| Layer | Teknologi |
|-------|-----------|
| Framework | Odoo 18 |
| Runtime | Python 3.12 (dikompilasi ke `.so`) |
| Database | PostgreSQL 16 |
| UI | XML views + OWL JS |
| Website | Odoo Website (QWeb) |
| Mobile | JSON API (`/api/v1/mobile/...`, API key) |
| Deployment | Docker / Docker Compose (image terkompilasi) |

---

## 📋 Kebutuhan server

| Item | Minimum | Rekomendasi |
|------|---------|-------------|
| CPU | 2 vCPU | 4 vCPU |
| RAM | 4 GB | 8 GB |
| Disk | 20 GB | 40 GB SSD |
| OS | Linux amd64 | Ubuntu 22.04/24.04 LTS |
| Docker | Engine 24+ & Compose v2 | versi terbaru |
| Port | 8069 (di belakang TLS proxy) | 80/443 |

---

## 📦 Deployment

Ringkas:

```bash
# 1. muat image rilis
docker load -i darash-church-management-2.4.0.tar.gz

# 2. ekstrak paket deployment
tar xzf darash-church-management-2.4.0-deploy.tar.gz
cd darash-church-management-2.3.0

# 3. siapkan .env (password acak) + mulai container
./scripts/setup.sh

# 4. buat database, instal modul, atur admin
./scripts/init.sh
```

Perintah operasional: `make help` (backup, restore, upgrade, health, verify,
shell, psql). Detail, TLS, keamanan, dan troubleshooting ada di
**[DEPLOYMENT.md](DEPLOYMENT.md)** dan **[docs/INSTALLATION_GUIDE.md](docs/INSTALLATION_GUIDE.md)**.

### Operasional harian

```bash
docker compose ps                 # status
docker compose logs -f web        # log
./scripts/backup.sh               # database + filestore
./scripts/healthcheck.sh          # health report
./scripts/verify-image.sh         # bukti tidak ada .py/.pyc
./scripts/upgrade.sh              # backup + upgrade + start
```

Pasang backup harian via cron:

```cron
0 2 * * * cd /srv/darash && ./scripts/backup.sh >> backups/backup.log 2>&1
```

---

## 🔐 Keamanan rilis

- Container berjalan sebagai user `odoo` (non-root).
- Database hanya di jaringan internal Compose.
- `list_db = False` — database manager tertutup.
- Konfigurasi dirender saat start dengan `umask 077`; secret bisa dibaca dari
  `DB_PASSWORD_FILE` / `ADMIN_PASSWD_FILE` (Docker secrets).
- Tidak ada file `.py`/`.pyc` modul yang bisa dibaca atau diedit dari image.
- Backup berupa dump PostgreSQL standar + filestore — bisa diambil kapan saja.

---

## 📚 Dokumentasi

| Dokumen | Isi |
|---------|-----|
| [DEPLOYMENT.md](DEPLOYMENT.md) | Instalasi produksi, TLS, backup/restore, upgrade, troubleshooting |
| [docs/INSTALLATION_GUIDE.md](docs/INSTALLATION_GUIDE.md) | Kebutuhan & langkah instalasi (termasuk konteks source untuk pengembang) |
| [docs/USER_GUIDE.md](docs/USER_GUIDE.md) | Panduan penggunaan harian (Bahasa Indonesia) |
| [CHANGELOG.md](CHANGELOG.md) | Riwayat rilis & catatan build terkompilasi |
| [docs/task.md](docs/task.md) | Scope, acceptance criteria, backlog |
| [docs/progress.md](docs/progress.md) | Log pekerjaan & bukti verifikasi pengembangan |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Panduan kontribusi |
| [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) | Kode etik komunitas |

---

## 🗺️ Struktur menu

```
Church Management
├── Dashboard
├── Master Data
│   ├── Member Types / Care Cells / Donation Types
│   ├── Sacrament Types / Event Roles / Musician Roles
├── Sunday School
│   ├── Classes / Teachers / Students
│   ├── Sessions / Attendance
│   └── Configuration
├── Mission
│   ├── Dashboard
│   ├── Mission Trips / Missionaries / Participants
│   ├── Mission Support
│   └── Configuration
└── Operations
    ├── Event Rosters / Musician Schedule
    ├── Baptism Registrations / Marriage Registrations
    ├── Pray Requests
    └── Church Calendar
```

---

## 📜 Riwayat versi

| Versi | Tanggal | Perubahan |
|-------|---------|-----------|
| **2.3.0** | 2026-12-06 | **Rilis v2 terkompilasi** — modul Python menjadi native extension, image Docker multi-stage tanpa `.py`/`.pyc`, tooling deployment (setup/init/backup/restore/upgrade/verify), image demo terpisah. Fitur modul: mobile API (kalender, misi, dukungan), mission, Sunday school, dashboard grafik. |
| 2.3.0 | 2026-11-21 | Mobile API foundation: API key, konteks per request, envelope JSON, endpoint kalender/misi. |
| 2.2.0 | 2026-10-25 | Modul **Mission** lengkap + dashboard + sample data. |
| 2.1.0 | 2026-10-24 | **Sunday School** + dashboard grafik (board). |
| 2.0.0 | 2026-08-09 | Branding **Darash**, homepage bertema, halaman Christianity News. |
| 1.2.0 | 2026-08-09 | Website polish, berita, SEO. |
| 1.1.1 | 2026-08-08 | Perbaikan menu load-order saat instalasi baru. |
| 1.1.0 | 2026-08-08 | Permohonan doa + kalender. |

---

## 👤 Penulis

**Prihadi** — [prihadi.r@gmail.com](mailto:prihadi.r@gmail.com)

## 📄 Lisensi

**Custom license** — gratis digunakan untuk keperluan **non-komersial**
(pribadi, gereja, pelayanan, non-profit, pendidikan) dan boleh didistribusikan
apa adanya. **Penggunaan komersial dan setiap modifikasi memerlukan izin
tertulis pemilik.** Lihat [LICENSE](LICENSE).
