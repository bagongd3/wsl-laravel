#!/bin/bash

echo "===================================================="
echo "   🚀 WSL-LARAVEL UNIVERSAL BOILERPLATE INITIALIZER   "
echo "===================================================="

# 0. Beri Nama Aplikasi
read -p "Masukkan nama folder/proyek Anda (misal: lara-exp): " APP_NAME
if [ -z "$APP_NAME" ]; then APP_NAME="laravel-universal"; fi

# 1. Pilih Versi Laravel
read -p "1. Ingin install Laravel versi berapa? (Contoh: 11, 13, latest) [latest]: " LARAVEL_VERSION
if [ -z "$LARAVEL_VERSION" ]; then LARAVEL_VERSION="latest"; fi

# 2. Pilih Versi PHP
echo "2. Pilih Versi PHP:"
echo "   - Ketik versi (misal: 8.2, 8.3) [8.3]"
echo "   - Ketik 'no' jika tidak ingin menyertakan container PHP"
read -p "Masukkan pilihan [8.3]: " PHP_VERSION
if [ -z "$PHP_VERSION" ]; then PHP_VERSION="8.3"; fi

# Logika Blok PHP di Docker Compose
PHP_BLOCK=""
if [ "${PHP_VERSION,,}" == "no" ]; then
    echo "⚠️ Container PHP ditiadakan dari konfigurasi Docker Compose."
    PHP_BLOCK=""
else
    PHP_BLOCK="lara_app:
    image: bitnami/laravel:${LARAVEL_VERSION}
    container_name: ${APP_NAME}_backend
    restart: always
    environment:
      - DB_CONNECTION=\${DB_CONN}
    volumes:
      - .:/app
    networks:
      - database_network"
fi

# 3. Pilih Web Server
echo "3. Pilih Web Server:"
echo "   1) Nginx (Rekomendasi)"
echo "   2) Apache"
echo "   3) No (Gunakan bawaan framework / Bitnami)"
read -p "Masukkan pilihan (1/2/3) [1]: " WEB_CHOICE

WEB_SERVER_BLOCK=""
if [ "$WEB_CHOICE" == "2" ]; then
    echo "ℹ️ Menggunakan Web Server Apache (php:apache setup)..."
    WEB_SERVER_BLOCK="lara_web:
    image: php:${PHP_VERSION}-apache
    container_name: ${APP_NAME}_apache
    restart: always
    volumes:
      - .:/var/www/html
      - ./docker/apache/laravel.conf:/etc/apache2/sites-available/000-default.conf
    command: sh -c \"a2enmod rewrite && apache2-foreground\"
    networks:
      - database_network"
    PHP_BLOCK=""
elif [ "$WEB_CHOICE" == "3" ]; then
    WEB_SERVER_BLOCK=""
else
    # Jika memilih Nginx
    WEB_SERVER_BLOCK="lara_web:
    image: nginx:alpine
    container_name: ${APP_NAME}_nginx
    restart: always
    volumes:
      - .:/var/www
      - ./docker/nginx:/etc/nginx/conf.d
    networks:
      - database_network"
fi

# 4. Pilih Database
echo "4. Pilih Database:"
echo "   1) PostgreSQL"
echo "   2) MySQL"
echo "   3) No (Pakai DB Global / SQLite)"
read -p "Masukkan pilihan (1/2/3) [3]: " DB_CHOICE

DB_BLOCK=""
DB_CONN="sqlite"
if [ "$DB_CHOICE" == "1" ]; then
    DB_CONN="pgsql"
    DB_BLOCK="lara_db:
    image: postgres:16-alpine
    container_name: ${APP_NAME}_postgres
    environment:
      POSTGRES_DB: ${APP_NAME}_db
      POSTGRES_PASSWORD: rootpassword
    volumes:
      - pg_data:/var/lib/postgresql/data
    networks:
      - database_network"
elif [ "$DB_CHOICE" == "2" ]; then
    DB_CONN="mysql"
    DB_BLOCK="lara_db:
    image: mysql:8.0
    container_name: ${APP_NAME}_mysql
    environment:
      MYSQL_DATABASE: ${APP_NAME}_db
      MYSQL_ROOT_PASSWORD: rootpassword
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - database_network"
fi

# 5. Konfirmasi Pembuatan docker-compose.yml
echo "5. Buat file docker-compose.yml?"
read -p "   Jawab (Yes/No) [Yes]: " DOCKER_CONFIRM
if [ -z "$DOCKER_CONFIRM" ]; then DOCKER_CONFIRM="Yes"; fi

echo "----------------------------------------------------"
echo "⏳ Memproses pembuatan environment & framework..."

# Buat folder proyek asli di luar repo boilerplate ini agar struktur git tidak bertumpuk
mkdir -p ../$APP_NAME
docker run --rm -v "$(pwd)/..":/app -w /app composer create-project laravel/laravel $APP_NAME --prefer-dist

# Masuk ke folder proyek baru yang berhasil dibuat
cp -r docker ../$APP_NAME/
cd ../$APP_NAME

# Jalankan Logika jika Jawaban Pertanyaan Ke-5 adalah YES
if [ "${DOCKER_CONFIRM,,}" == "yes" ] || [ "${DOCKER_CONFIRM,,}" == "y" ]; then
    
    # Mulai meracik file docker-compose.yml secara dinamis
    echo "services:" > docker-compose.yml
    
    if [ ! -z "$PHP_BLOCK" ]; then
        cat <<EOF >> docker-compose.yml
  lara_app:
    image: bitnami/laravel:${LARAVEL_VERSION}
    container_name: ${APP_NAME}_backend
    restart: always
    environment:
      - DB_CONNECTION=${DB_CONN}
    volumes:
      - .:/app
    networks:
      - database_network

EOF
    fi

    if [ ! -z "$WEB_SERVER_BLOCK" ]; then
        cat <<EOF >> docker-compose.yml
  ${WEB_SERVER_BLOCK}

EOF
    fi

    if [ ! -z "$DB_BLOCK" ]; then
        cat <<EOF >> docker-compose.yml
  ${DB_BLOCK}

EOF
    fi

    # Tambahkan penutup network global
    cat <<EOF >> docker-compose.yml
networks:
  database_network:
    external: true
EOF

    echo "✅ File docker-compose.yml berhasil diracik!"
    echo "----------------------------------------------------"
    
    # MODIFIKASI TERAKHIR: Pertanyaan Eksekusi Docker Up
    echo "🤔 Jalankan container Docker sekarang via 'docker compose up -d'?"
    read -p "   Jawab (Yes/No) [Yes]: " RUN_DOCKER
    if [ -z "$RUN_DOCKER" ]; then RUN_DOCKER="Yes"; fi

    if [ "${RUN_DOCKER,,}" == "yes" ] || [ "${RUN_DOCKER,,}" == "y" ]; then
        echo "🚀 Menyalakan Container Docker untuk $APP_NAME..."
        docker compose up -d
        echo "===================================================="
        echo "🎉 SUKSES! Proyek $APP_NAME dan Container Anda sudah AKTIF."
        echo "👉 Silakan daftarkan ${APP_NAME}.test ke NPM Anda."
        echo "===================================================="
    else
        echo "===================================================="
        echo "🎉 SUKSES! Proyek $APP_NAME dan file konfigurasi Docker selesai."
        echo "🛑 Sesuai request, container TIDAK dinyalakan otomatis."
        echo "📂 Jalankan manual nanti dengan mengetik: cd ../$APP_NAME && docker compose up -d"
        echo "===================================================="
    fi
else
    echo "===================================================="
    echo "🎉 SUKSES! Framework Laravel berhasil di-install."
    echo "⚠️ Sesuai permintaan Anda, docker-compose.yml TIDAK dibuat."
    echo "📂 Folder proyek Anda siap dimodifikasi manual di: ../$APP_NAME"
    echo "===================================================="
fi