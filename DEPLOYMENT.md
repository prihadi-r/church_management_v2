# Darash - Church Management 2.4.0

**Sistem manajemen gereja untuk Odoo 18.** Rilis produksi ini dikirim sebagai
image Docker yang sudah dikompilasi: tidak ada file Python sumber dan tidak ada
file `.pyc` di dalam image.

---

## 1. Apa isi paket ini

| Item | Keterangan |
|------|------------|
| `docker-compose.yml` | Odoo 18 (Darash) + PostgreSQL 16 |
| `.env.example` | Template konfigurasi; `scripts/setup.sh` membuat `.env` berisi password acak |
| `scripts/setup.sh` | Menyiapkan `.env`, memuat image, menyalakan container |
| `scripts/init.sh` | Membuat database, menginstal modul, mengatur akun administrator |
| `scripts/backup.sh` / `restore.sh` | Backup dan restore database + filestore |
| `scripts/healthcheck.sh` | Cek cepat status container, HTTP, dan versi |
| `scripts/verify-image.sh` | Membuktikan image tidak memuat `.py`/`.pyc` modul |
| `scripts/upgrade.sh` | Prosedur upgrade ke image rilis berikutnya |
| `scripts/verify-image.sh` | Membuktikan image tidak memuat `.py`/`.pyc` modul |
| `docs/` | User guide, installation guide, changelog, catatan pengembangan |
| `backups/` | Folder backup (dibuat otomatis, permission 700) |
| `LICENSE` | Lisensi Darash |

## 2. Kebutuhan server

- Docker Engine 24+ dengan Compose v2
- 2 vCPU, 4 GB RAM, 20 GB disk (minimum); 4 vCPU / 8 GB untuk jemaat besar
- Linux (Ubuntu 22.04/24.04 LTS direkomendasikan)
- Port 8069 (atau `HTTP_PORT` lain) — sebaiknya di belakang reverse proxy TLS

## 3. Instalasi (3 langkah)

```bash
# 1. Muat image (jika belum ada di server)
docker load -i darash-church-management-2.4.0.tar.gz

# 2. Siapkan .env + nyalakan container
./scripts/setup.sh

# 3. Buat database, instal modul, atur admin
./scripts/init.sh
```

`init.sh` mencetak URL, login, dan password administrator satu kali. **Ganti
password itu setelah login pertama.**

Buka `http://<ip-server>:8069`. Modul `website`, `crm`, `event`, `account`, dan
`board` terpasang otomatis sebagai dependensi.

> Modul ini membutuhkan aplikasi **Website**. Instalasi otomatis sudah
> menanganinya; jangan menonaktifkan `website` setelahnya.

## 4. Setelah instalasi

1. **Ganti password admin** — Preferences → Account Security.
2. **Buat user staf** — Settings → Users, lalu beri grup
   *Church Management* (Read Only / Write Only / Full Access). Tanpa grup ini
   menu Darash tidak muncul.
3. **Isi master data** — Member Types, Care Cells, Donation Types, Sacrament
   Types, Event Roles, Musician Roles, lalu kelas Sekolah Minggu.
4. **Atur zona waktu & mata uang** — Settings → Companies.
5. **Pasang TLS** (lihat bagian 7) sebelum membuka akses dari internet.

## 5. Operasional harian

```bash
docker compose ps                 # status
docker compose logs -f web        # log realtime
docker compose restart web        # restart Odoo
./scripts/backup.sh               # backup database + filestore
./scripts/healthcheck.sh          # cek kesehatan
```

Backup berjalan manual secara default. **Pasang cron harian**:

```cron
0 2 * * * cd /srv/darash && ./scripts/backup.sh >> backups/backup.log 2>&1
```

Simpan salinan backup di mesin lain (S3, rsync, NAS). Backup di server yang sama
bukan backup.

## 6. Update & upgrade

1. Minta/muat image rilis baru (`darash/church-management:<versi>`).
2. Ubah `DARASH_IMAGE` di `.env`.
3. Jalankan `./scripts/upgrade.sh` — script ini membackup dulu, menghentikan web,
   menjalankan `-u church_management`, lalu menyalakan kembali.

Catatan: build ini dikompilasi, sehingga **script migrasi Python tidak disertakan**.
Upgrade antar-rilis resmi ditangani oleh proses `-u` Odoo (skema & data XML).
Jika Anda memodifikasi modul, minta build khusus ke pemilik produk.

## 7. Produksi: TLS dan keamanan

Contoh Caddy (TLS otomatis) di depan container:

```caddyfile
gereja.example.org {
    reverse_proxy 127.0.0.1:8069
}
```

Checklist:

- [ ] `list_db = False` sudah aktif (default image) — database manager tertutup.
- [ ] Hanya port 80/443 terbuka; port 8069 tidak diekspos ke internet.
- [ ] `ADMIN_PASSWD` dan `DB_PASSWORD` unik, disimpan di `.env` (chmod 600).
- [ ] Backup harian + salinan off-site.
- [ ] Update image Odoo/PostgreSQL untuk patch keamanan.
- [ ] Batasi akses SSH; gunakan user non-root untuk deployment.

## 8. Arsitektur

```
        Internet
           |
     [ TLS proxy ]            (Caddy / nginx / Traefik)
           |
   +-------+--------+
   |  darash_web    |  Odoo 18 + modul terkompilasi (.so)
   |  :8069         |  volume: darash-filestore (/var/lib/odoo)
   +-------+--------+
           | private network
   +-------+--------+
   |  darash_db     |  PostgreSQL 16
   |  :5432         |  volume: darash-db
   +----------------+
```

Tidak ada source code yang di-mount ke container. Modul berada di
`/mnt/extra-addons/church_management` sebagai native extension (`.so`).

## 9. "Tanpa file Python" - apa artinya

Build ini mengompilasi seluruh modul Python Darash menjadi native extension
CPython (`.so`) memakai Cython 3.0.11. Konsekuensinya:

- Tidak ada `*.py` modul di image (hanya `__manifest__.py`, yang dibaca Odoo
  sebagai data).
- Tidak ada `*.pyc` sama sekali (`PYTHONDONTWRITEBYTECODE=1`).
- Kode tidak dapat dibuka/diedit sebagai teks; perubahan memerlukan persetujuan
  pemilik sesuai `LICENSE`.
- Karena dikompilasi native, image terikat pada arsitektur `linux/amd64` dan
  Python 3.12 (image Odoo 18). Jangan menukar base image tanpa rebuild.

Verifikasi sendiri:

```bash
./scripts/verify-image.sh
# .py files (manifest excluded): 0
# .pyc files:                   0
# .so modules:                  62
# PASS: compiled release, no Python source, no bytecode
```

## 10. Troubleshooting

| Gejala | Penyebab umum | Solusi |
|--------|---------------|--------|
| `web` restart terus | Password DB di `.env` berbeda dengan volume PostgreSQL lama | Samakan `DB_PASSWORD`, atau hapus volume DB untuk instalasi baru |
| Menu Darash tidak muncul | User belum diberi grup Church Management | Settings → Users → grup *Full Access* |
| `Unmet dependencies: website` | Website tidak terpasang | `./scripts/init.sh` menginstal `church_management` + dependensinya |
| Halaman publik 500 | Filestore tidak konsisten setelah restore | Restore ulang database + filestore dari timestamp yang sama |
| Port bentrok | 8069 dipakai aplikasi lain | Ubah `HTTP_PORT` di `.env`, lalu `docker compose up -d` |

Log lengkap: `docker compose logs --tail=200 web`.

## 11. Lisensi & dukungan

Darash gratis digunakan untuk keperluan **non-komersial** dan boleh
didistribusikan apa adanya. **Penggunaan komersial dan setiap modifikasi
memerlukan izin tertulis pemilik.** Lihat [LICENSE](LICENSE).

- Pemilik: Prihadi — prihadi.r@gmail.com
- Kode sumber & issue: https://github.com/prihadi-r/church_management
