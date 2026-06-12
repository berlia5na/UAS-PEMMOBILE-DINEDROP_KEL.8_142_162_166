# 🚀 Panduan Deploy Backend DineDrop (Laravel 11) — Gratis

## Opsi Terpilih: Railway.app (Paling Mudah & Gratis)

Railway menyediakan hosting Laravel + MySQL gratis dengan **500 jam/bulan** (cukup untuk development dan demo UAS).

---

## Prasyarat
- Akun GitHub (untuk connect ke Railway)
- Git sudah terinstall
- Project sudah di GitHub repository

---

## Langkah 1: Push Backend ke GitHub

```bash
# Di folder dinedrop (Laravel)
cd "d:\kuliah\pemob\projek UAS\dinedrop"

git init
git add .
git commit -m "initial: DineDrop Laravel backend"

# Buat repo baru di github.com lalu:
git remote add origin https://github.com/USERNAME/dinedrop-backend.git
git push -u origin main
```

### ⚠️ Pastikan file `.gitignore` sudah include:
```
/vendor
/.env
/node_modules
/public/storage
```

---

## Langkah 2: Setup Railway

1. Buka [railway.app](https://railway.app) → Sign in with GitHub
2. Klik **New Project** → **Deploy from GitHub Repo**
3. Pilih repo `dinedrop-backend`
4. Railway otomatis detect Laravel dan mulai deploy

---

## Langkah 3: Tambah MySQL Database

1. Di Railway project → **New** → **Database** → **MySQL**
2. Klik database yang baru dibuat → tab **Variables**
3. Catat: `MYSQL_HOST`, `MYSQL_PORT`, `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`

---

## Langkah 4: Set Environment Variables

Di Railway → project Laravel → tab **Variables**, tambahkan:

```env
APP_NAME=DineDrop
APP_ENV=production
APP_KEY=base64:S4Lr643WNku3xRYhuzuNbt5AX92OGtEQctsR6gpO8O0=
APP_DEBUG=false
APP_URL=https://[URL-RAILWAY-KAMU].railway.app

DB_CONNECTION=mysql
DB_HOST=${{MySQL.MYSQL_HOST}}
DB_PORT=${{MySQL.MYSQL_PORT}}
DB_DATABASE=${{MySQL.MYSQL_DATABASE}}
DB_USERNAME=${{MySQL.MYSQL_USER}}
DB_PASSWORD=${{MySQL.MYSQL_PASSWORD}}

SESSION_DRIVER=cookie
CACHE_STORE=array
QUEUE_CONNECTION=sync
FILESYSTEM_DISK=public

MAIL_MAILER=smtp
MAIL_HOST=sandbox.smtp.mailtrap.io
MAIL_PORT=2525
MAIL_USERNAME=d83e387b258300
MAIL_PASSWORD=6b7ce57216b713
MAIL_FROM_ADDRESS=noreply@dinedrop.com
MAIL_FROM_NAME=DineDrop
```

> **Catatan**: Salin nilai `${{MySQL.xxx}}` langsung dari Railway — Railway otomatis inject nilai database.

---

## Langkah 5: Tambah `railway.json` (Build Config)

Buat file `railway.json` di root project Laravel:

```json
{
  "$schema": "https://railway.app/railway-schema.json",
  "build": {
    "builder": "NIXPACKS"
  },
  "deploy": {
    "startCommand": "php artisan serve --host=0.0.0.0 --port=$PORT",
    "healthcheckPath": "/api/bundling"
  }
}
```

Buat juga `nixpacks.toml` di root:

```toml
[phases.setup]
nixPkgs = ["php82", "php82Extensions.pdo", "php82Extensions.pdo_mysql", 
           "php82Extensions.mbstring", "php82Extensions.openssl",
           "php82Extensions.tokenizer", "php82Extensions.xml",
           "php82Extensions.ctype", "php82Extensions.bcmath",
           "php82Extensions.gd", "composer"]

[phases.install]
cmds = ["composer install --no-dev --optimize-autoloader"]

[phases.build]
cmds = [
  "php artisan key:generate --force",
  "php artisan config:cache",
  "php artisan route:cache",
  "php artisan migrate --force",
  "php artisan db:seed --force",
  "php artisan storage:link"
]

[start]
cmd = "php artisan serve --host=0.0.0.0 --port=$PORT"
```

---

## Langkah 6: Push dan Deploy

```bash
git add railway.json nixpacks.toml
git commit -m "add: railway deployment config"
git push origin main
```

Railway akan otomatis **re-deploy** setiap kali ada push ke `main`.

---

## Langkah 7: Update URL di Flutter

Setelah deploy berhasil, Railway memberikan URL seperti:
`https://dinedrop-backend-production.railway.app`

Update `api_constants.dart`:

```dart
// SEBELUM (local):
static const String baseUrl = 'http://192.168.1.7:8000/api';

// SESUDAH (Railway):
static const String baseUrl = 'https://dinedrop-backend-production.railway.app/api';
```

---

## Alternatif Lain (Jika Railway Tidak Cocok)

### Render.com
- Gratis tapi cold start ~30 detik
- Setup mirip Railway
- [render.com](https://render.com)

### InfinityFree / 000webhost
- Gratis tapi **tidak support** `php artisan serve`
- Perlu setup LAMP manually
- Tidak direkomendasikan untuk Laravel

---

## Testing Lokal (Sementara)

Untuk testing tanpa deploy, gunakan **ngrok**:

```bash
# Install ngrok: ngrok.com/download
# Jalankan backend:
php artisan serve

# Di terminal lain:
ngrok http 8000
```

Ngrok memberikan URL publik sementara seperti:
`https://xxxx.ngrok-free.app`

Update `api_constants.dart` dengan URL ngrok tersebut.

---

## Troubleshooting

| Masalah | Solusi |
|---------|--------|
| 500 Internal Server Error | Cek Railway logs, pastikan `APP_KEY` di-set |
| Migration failed | Cek DB credentials di Variables |
| CORS error dari Flutter | Tambah `cors.php` config |
| Storage link error | Jalankan `php artisan storage:link` di Railway console |

---

## CORS Config (Penting untuk Flutter)

Edit `config/cors.php`:

```php
'paths' => ['api/*'],
'allowed_origins' => ['*'],
'allowed_methods' => ['*'],
'allowed_headers' => ['*'],
'exposed_headers' => [],
'max_age' => 0,
'supports_credentials' => false,
```
