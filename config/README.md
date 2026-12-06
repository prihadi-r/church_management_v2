# Referensi konfigurasi Odoo

`odoo.conf.template` adalah salinan template yang dipakai image rilis. Saat
container start, entrypoint merender file ini menjadi `/var/lib/odoo/darash.conf`
menggunakan environment dari `.env` (lihat `../DEPLOYMENT.md`).

File ini **tidak** di-mount oleh `docker-compose.yml`; ia disertakan agar
operator bisa melihat opsi yang aktif (addons path, worker, `list_db = False`,
`proxy_mode`, dan sebagainya).
