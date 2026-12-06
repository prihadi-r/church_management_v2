# Darash Church Management — v2.3.0

Rilis produksi pertama dari kanal **v2**: Darash dikirim sebagai **image Docker
terkompilasi** untuk Odoo 18, tanpa source Python dan tanpa `.pyc` di dalam
image.

## Yang baru di rilis ini

- **Build terkompilasi (Cython 3.0.11).** 62 modul Python Darash menjadi native
  extension `.so` (`linux/amd64`, CPython 3.12).
- **Image multi-stage** `odoo:18` + PostgreSQL 16, berjalan sebagai user
  non-root, healthcheck `/web/health`, database tidak dipublikasikan ke host,
  database manager dimatikan.
- **Tooling deployment:** `setup.sh`, `init.sh`, `backup.sh`, `restore.sh`,
  `upgrade.sh`, `healthcheck.sh`, `verify-image.sh`, Makefile.
- **Rilis bersih dari data contoh.** Master data tetap (14 tipe anggota,
  10 tipe persembahan, 5 tipe sakramen, 7 peran musisi, 6 bidang/tipe misi,
  7 status komsel, 5 level kelas). Image demo tersedia terpisah untuk sales.
- **Administrator otomatis** mendapat grup *Church Management → Full Access*
  saat `init.sh` dijalankan.
- **Mobile API** — kalender, dashboard misi, master data misi, trip,
  misionaris, agency, dan dukungan misi dengan autentikasi API key.
- **Modul fitur:** jemaat & komsel, jadwal ibadah & musisi, baptisan &
  pernikahan dengan alur persetujuan, sekolah minggu + absensi, misi, berita
  RSS, kalender publik, form doa.

## Isi aset rilis

| Aset | Isi |
|------|-----|
| `darash-church-management-2.3.0.tar.gz` | Image produksi (2,96 GB, terkompresi 650 MB) — `docker load` |
| `darash-church-management-2.3.0-deploy.tar.gz` | `docker-compose.yml`, `.env.example`, Makefile, `scripts/`, `config/`, dokumentasi, screenshot |
| `SHA256SUMS` | Checksum kedua aset |

Setelah mengunduh, verifikasi dengan `sha256sum -c SHA256SUMS` sebelum
`docker load`.

## Instalasi

```bash
docker load -i darash-church-management-2.3.0.tar.gz
tar xzf darash-church-management-2.3.0-deploy.tar.gz
cd darash-church-management-2.3.0
./scripts/setup.sh   # .env + password acak, start container
./scripts/init.sh    # database, modul, akun admin
```

Buka `http://<server>:8069`, login dengan kredensial yang dicetak `init.sh`,
lalu ganti password. Pasang TLS reverse proxy sebelum membuka akses publik.

## Verifikasi

```bash
./scripts/verify-image.sh
# .py files (manifest excluded): 0
# .pyc files:                   0
# .so modules:                  62
# PASS: compiled release, no Python source, no bytecode
```

Uji yang sudah dilakukan pada build ini: instalasi database bersih
(`church_management` → `installed`), health `pass`, halaman publik 200, CRUD
baptisan via XML-RPC, backup 2,3 MB + filestore 3,2 MB, dan restore penuh
(record kembali, 434 file filestore pulih).

## Kompatibilitas

- Odoo 18 · PostgreSQL 16 · Python 3.12 · `linux/amd64`
- Docker Engine 24+ dan Compose v2
- Server minimum 2 vCPU / 4 GB RAM / 20 GB disk

## Batasan yang diketahui

- Image terikat platform; ganti base image berarti build ulang.
- Script migrasi `.py` tidak disertakan; upgrade memakai `odoo -u`.
- Aplikasi Flutter belum disertakan — yang tersedia adalah API-nya.
- Tema homepage publik (`church_theme`) adalah modul terpisah.
- Kartu kanban baptisan/pernikahan masih menempelkan tanggal dan nama
  (perbaikan UI dijadwalkan).

## Lisensi

Gratis digunakan untuk keperluan **non-komersial** (gereja, pelayanan,
non-profit, pendidikan) dan boleh didistribusikan apa adanya. **Penggunaan
komersial dan setiap modifikasi memerlukan izin tertulis pemilik.**
Lihat [LICENSE](LICENSE).

---

**Full changelog:** [CHANGELOG.md](CHANGELOG.md) ·
**Deployment:** [DEPLOYMENT.md](DEPLOYMENT.md)
