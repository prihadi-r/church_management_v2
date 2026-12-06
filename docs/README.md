# Dokumentasi Darash

| Dokumen | Untuk siapa | Isi |
|---------|-------------|-----|
| [../README.md](../README.md) | Semua | Ringkasan produk, fitur, screenshot, quick start |
| [../DEPLOYMENT.md](../DEPLOYMENT.md) | Tim IT / operator | Instalasi produksi, TLS, backup/restore, upgrade, troubleshooting |
| [INSTALLATION_GUIDE.md](INSTALLATION_GUIDE.md) | Pengembang / integrator | Kebutuhan sistem, dependensi, instalasi dari source |
| [USER_GUIDE.md](USER_GUIDE.md) | Staf gereja | Panduan penggunaan harian (Bahasa Indonesia) |
| [../CHANGELOG.md](../CHANGELOG.md) | Semua | Riwayat rilis dan catatan build terkompilasi |
| [task.md](task.md) | Pengembang | Scope, acceptance criteria, backlog |
| [progress.md](progress.md) | Pengembang | Log pekerjaan dan bukti verifikasi |
| [TASK-FLUTTER-CONTROLLER.md](TASK-FLUTTER-CONTROLLER.md) | Pengembang mobile | Breakdown endpoint API untuk aplikasi Flutter |

## Konteks rilis v2

Repositori ini **tidak memuat file Python**. Modul dikompilasi menjadi native
extension (`.so`) di dalam image Docker; sumber hanya dipegang pemelihara.
Konsekuensi yang perlu diketahui operator:

- Instalasi selalu lewat image Docker, bukan menyalin folder addon.
- `migrations/` tidak disertakan; upgrade memakai `odoo -u church_management`
  melalui `scripts/upgrade.sh`.
- Image terikat `linux/amd64` dan Python 3.12 (base Odoo 18).
