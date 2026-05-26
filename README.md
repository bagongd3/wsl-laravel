# 🚀 WSL-Laravel Universal Boilerplate

Sebuah *interactive automation boilerplate* untuk menginisialisasi proyek **Laravel** murni di dalam lingkungan **WSL 2 (Ubuntu/Zsh)** dengan opsi arsitektur Docker yang dinamis dan universal.

Tidak perlu lagi menginstal PHP, Composer, atau database secara *native* di Windows/WSL Anda. Skrip ini memanfaatkan Docker temporary untuk mengunduh framework, meracik file `docker-compose.yml` secara otomatis berdasarkan jawaban Anda, dan menghubungkannya langsung ke jaringan Nginx Proxy Manager (NPM) global.

---

## 🏗️ Fitur Utama (Universal Stack)

Melalui dialog interaktif, Anda bisa menentukan kombinasi *stack* untuk setiap proyek eksperimen atau *production*:
* **Versi Framework:** Menentukan versi Laravel secara bebas (11, 13, atau `latest`).
* **Versi Mesin PHP:** Memilih versi PHP (8.2, 8.3) atau memilih `no` jika ingin menggunakan PHP luar.
* **Web Server:** Opsi otomatisasi menggunakan **Nginx (Reverse Proxy)** atau **Apache (`mod_rewrite` auto-on)**.
* **Database Dinamis:** Terintegrasi langsung dengan pilihan **PostgreSQL**, **MySQL**, atau tanpa DB lokal (menggunakan SQLite / DB Global).
* **Kendali Eksekusi:** Pilihan penuh untuk membuat file konfigurasi saja atau langsung menyalakan kontainer Docker.

---

## 📂 Struktur Repositori

```text
wsl-laravel/
├── init.sh                  # Pusat kendali dialog interaktif (Bash Script)
├── README.md                # Dokumentasi petunjuk penggunaan
└── docker/                  # Folder template konfigurasi web server
    ├── nginx/
    │   └── default.conf     # Konfigurasi universal Nginx reverse proxy
    └── apache/
        └── laravel.conf     # Konfigurasi universal Apache VirtualHost & Rewrite

```

---

## 🛠️ Prasyarat (Prerequisites)

Sebelum menjalankan skrip ini, pastikan ekosistem Docker WSL 2 Anda sudah memiliki:

1. **Docker Desktop / Docker Engine** berjalan di WSL 2.
2. **Docker Network Global** bernama `database_network`. Jika belum ada, buat dengan perintah:
```bash
docker network create database_network

```


3. **Nginx Proxy Manager** berjalan secara global untuk menangkap Pretty URL `.test`.

---

## 🚀 Cara Penggunaan

### 1. Clone Repositori

Masuk ke direktori proyek Anda di WSL (misal `~/projects/`), lalu clone repo ini:

```bash
git clone https://github.com/bagongd3/wsl-laravel.git
cd wsl-laravel

```

### 2. Beri Izin Eksekusi Skrip

Pastikan file `init.sh` memiliki izin untuk dieksekusi oleh sistem Linux:

```bash
chmod +x init.sh

```

### 3. Jalankan Generator Interaktif

Mulai racik proyek Laravel baru Anda dengan mengetik:

```bash
./init.sh

```

### 4. Alur Pertanyaan yang Akan Muncul:

1. **Nama Proyek:** Nama folder yang akan dibuat (misal: `lara-exp`). Folder akan otomatis dibuat sejajar (*peer*) dengan folder boilerplate ini agar struktur Git tidak bertabrakan.
2. **Versi Laravel:** Ketik versi yang diinginkan (default: `latest`).
3. **Versi PHP:** Ketik versi PHP atau ketik `no`.
4. **Web Server:** Pilih `1` untuk Nginx, `2` untuk Apache, atau `3` untuk tanpa web server tambahan.
5. **Database:** Pilih `1` untuk PostgreSQL, `2` untuk MySQL, atau `3` untuk SQLite.
6. **Create Configuration:** Konfirmasi pembuatan file `docker-compose.yml`.
7. **Execution Control:** Konfirmasi apakah ingin langsung menjalankan `docker compose up -d` atau tidak.

---

## 🌐 Menghubungkan ke Browser (Pretty URL)

Setelah kontainer dinyalakan (baik secara otomatis atau manual lewat `docker compose up -d` di dalam folder proyek baru):

1. **Update Hosts Windows:** Edit file `wsl-domain.bat` Anda di Windows, tambahkan `namaproyek.test` ke dalam daftar `DOMAINS`, lalu jalankan sebagai Administrator.
2. **Daftarkan di NPM (`proxy.test`):**
* Masuk ke dashboard Nginx Proxy Manager Anda.
* Tambahkan *Proxy Host* baru.
* **Domain Names:** `namaproyek.test`
* **Forward Hostname / IP:**
* Jika menggunakan Nginx: tembak `namaproyek_backend` port `3000` (atau port sesuai Nginx service).
* Jika menggunakan Apache: tembak `namaproyek_apache` port `80`.





---

## 📝 Catatan Pengembang

* Skrip ini otomatis menambahkan folder `docker/` ke proyek baru Anda untuk menyuplai file konfigurasi server web terpilih.
* Proyek baru akan dibuat di direktori `../<nama-proyek>`, sehingga folder boilerplate `wsl-laravel` ini tetap bersih dan bisa Anda gunakan kembali berkali-kali untuk proyek eksperimen lainnya!
