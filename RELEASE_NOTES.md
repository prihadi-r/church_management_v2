# Darash Church Management — v2.4.0

Rilis **kedua** dari kanal v2: Darash dikirim sebagai **image Docker
terkompilasi** untuk Odoo 18 — tanpa source Python dan tanpa `.pyc` di dalam
image. Fokus rilis ini adalah **keterlihatan kegiatan jemaat** di dalam aplikasi.

## Yang baru di rilis ini

### 🧑‍🤝‍🧑 Menu Congregations
Menu baru `Church Management → Congregations` membuka `res.partner` dengan
daftar yang dirancang untuk gereja:

- kolom **Nama, Tipe Anggota, Komsel, Telepon, Email, Kota**
  (kolom Pastor / Musician / Company opsional);
- filter cepat **Congregation**, **Pastors**, **Musicians**;
- group-by **Member Type** dan **Care Cell**;
- filter *Congregation* aktif otomatis sehingga yang tampil hanya jemaat
  terdaftar — chip filter dilepas untuk melihat seluruh kontak.

### 🗂️ Tab "Kegiatan Gereja" pada form kontak
Setiap kontak kini punya tab hanya-baca berisi **kegiatan apa saja yang
diikuti**, ditarik dari relasi yang sudah ada (**tanpa tabel baru**):

| Sub-tab | Isi |
|---|---|
| Komsel | komsel utama + keanggotaan (peran, tanggal gabung) |
| Misi | trip misi yang diikuti (peran, tanggal, konfirmasi) |
| Sekolah Minggu | sebagai siswa (kelas, status, tingkat kehadiran) dan guru |
| Ibadah & Event | penugasan petugas (event + peran) |
| Musisi | jadwal pelayanan (tanggal, peran, jam) |
| Sakramen | baptis dan pernikahan (sebagai mempelai pria/wanita) |
| Doa | permohonan doa yang diajukan |

Ditambah **lima smart button** di header form (Komsel, Misi, Sekolah Minggu,
Petugas Ibadah, Jadwal Musisi) yang menampilkan jumlah dan membuka daftar
terfilter. Tab dan tombol hanya tampil untuk grup **Church Management**.

### 📚 Dokumentasi
README (fitur & struktur menu) dan **USER_GUIDE bab 7.1–7.2** diperbarui;
`docs/USER_GUIDE.md` di paket ini sudah versi terbaru.

## Build

- **Cython 3.0.11** mengompilasi **62 modul Python** Darash menjadi native
  extension `.so` (`linux/amd64`, CPython 3.12).
- Image multi-stage `odoo:18` + PostgreSQL 16, user non-root, healthcheck
  `/web/health`, database tidak dipublikasikan ke host, database manager mati.
- Tidak ada `.py` modul dan tidak ada `.pyc` di dalam image
  (`PYTHONDONTWRITEBYTECODE=1`).

## Isi aset rilis

| Aset | Isi |
|------|-----|
| `darash-church-management-2.4.0.tar.gz` | Image produksi (±2,9 GB, terkompresi ±650 MB) — `docker load` |
| `darash-church-management-2.4.0-deploy.tar.gz` | `docker-compose.yml`, `.env.example`, Makefile, `scripts/`, `config/`, dokumentasi, screenshot |
| `SHA256SUMS` | Checksum kedua aset |

Verifikasi dengan `sha256sum -c SHA256SUMS` sebelum `docker load`.

## Instalasi baru

```bash
docker load -i darash-church-management-2.4.0.tar.gz
tar xzf darash-church-management-2.4.0-deploy.tar.gz
cd darash-church-management-2.4.0
./scripts/setup.sh   # .env + password acak, start container
./scripts/init.sh    # database, modul, akun admin
```

Buka `http://<server>:8069`, login dengan kredensial yang dicetak `init.sh`,
lalu ganti password. Pasang TLS reverse proxy sebelum membuka akses publik.

## Upgrade dari 2.3.0

Tidak ada perubahan skema database, tetapi **view, menu, dan label baru** harus
dimuat ulang:

```bash
docker load -i darash-church-management-2.4.0.tar.gz
tar xzf darash-church-management-2.4.0-deploy.tar.gz
cd darash-church-management-2.4.0      # timpa compose/Makefile lama
./scripts/setup.sh                     # .env lama dipertahankan bila ada
./scripts/upgrade.sh                   # odoo -u church_management
./scripts/healthcheck.sh
```

Setelah upgrade, menu **Congregations** muncul di bawah *Church Management* dan
tab **Kegiatan Gereja** muncul pada form kontak (untuk user bergrup Church
Management).

## Verifikasi

```bash
./scripts/verify-image.sh
# .py files (manifest excluded): 0
# .pyc files:                   0
# .so modules:                  62
# PASS: compiled release, no Python source, no bytecode
```

## Kompatibilitas

- Odoo 18 · PostgreSQL 16 · Python 3.12 · `linux/amd64`
- Docker Engine 24+ dan Compose v2
- Server minimum 2 vCPU / 4 GB RAM / 20 GB disk

## Batasan yang diketahui

- Image terikat platform; ganti base image berarti build ulang.
- Script migrasi `.py` tidak disertakan; upgrade memakai `odoo -u`.
- Aplikasi Flutter belum disertakan — yang tersedia adalah API-nya.
- Tema homepage publik (`church_theme`) adalah modul terpisah.
- Kartu kanban baptisan/pernikahan masih menempelkan tanggal dan nama.

## Lisensi

Gratis digunakan untuk keperluan **non-komersial** (gereja, pelayanan,
non-profit, pendidikan) dan boleh didistribusikan apa adanya. **Penggunaan
komersial dan setiap modifikasi memerlukan izin tertulis pemilik.**
Lihat [LICENSE](LICENSE).

---

**Full changelog:** [CHANGELOG.md](CHANGELOG.md) ·
**Deployment:** [DEPLOYMENT.md](DEPLOYMENT.md)
