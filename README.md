# wp-setup

Script otomatis untuk setup VPS Ubuntu tanpa control panel sebagai WordPress hosting — LEMP stack, keamanan, SSL, caching, dan cron dari satu menu interaktif.

[![CI](https://github.com/agoesset/wp-setup/actions/workflows/ci.yml/badge.svg)](https://github.com/agoesset/wp-setup/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## ✨ Fitur

- 🔐 **Security Setup** — Timezone, UFW Firewall, Fail2ban
- 🌐 **LEMP Stack** — NGINX, PHP 8.3, MariaDB
- 📝 **WordPress** — WP-CLI, auto install & config, per-site user + PHP-FPM pool
- 🚀 **Caching** — Redis Object Cache, WP Super Cache + NGINX
- ⏰ **Cron** — Server-side WP-Cron

## 📋 Requirements

- Ubuntu 22.04+ / Debian 11+
- Root access
- Domain yang sudah diarahkan ke IP VPS (untuk SSL)

---

## 🚀 Instalasi

### Opsi 1: Dengan Git

```bash
git clone https://github.com/agoesset/wp-setup.git
cd wp-setup/scripts

chmod +x vps-setup.sh
sudo ./vps-setup.sh
```

### Opsi 2: Tanpa Git (curl)

```bash
mkdir -p ~/vps-setup/lib ~/vps-setup/templates && cd ~/vps-setup

curl -sSLO https://raw.githubusercontent.com/agoesset/wp-setup/main/scripts/vps-setup.sh

for f in colors helpers rollback vps-security webserver wordpress caching site-cleanup performance security-enhanced ssh-keys; do
  curl -sSL "https://raw.githubusercontent.com/agoesset/wp-setup/main/scripts/lib/${f}.sh" -o "lib/${f}.sh"
done

for f in nginx.conf nginx-site.conf phpfpm-pool.conf wsc.conf; do
  curl -sSL "https://raw.githubusercontent.com/agoesset/wp-setup/main/scripts/templates/${f}" -o "templates/${f}"
done

chmod +x vps-setup.sh
sudo ./vps-setup.sh
```

### Opsi 3: One-liner

```bash
bash <(curl -sSL https://raw.githubusercontent.com/agoesset/wp-setup/main/scripts/install.sh)
```

---

## 📖 Penggunaan

Setelah menjalankan script, Anda akan melihat menu:

```
╔═══════════════════════════════════════════════════╗
║              VPS SETUP                            ║
║      Dynamic VPS Setup for WordPress Hosting      ║
╚═══════════════════════════════════════════════════╝

  1. 🔐 Initial VPS Setup (Security)
  2. 🌐 Install Webserver Stack
  3. 📝 Add WordPress Site
  4. 🚀 Setup Caching (Redis & WP Super Cache)
  5. ⏰ Setup Cron
  6. 📦 Full Installation (All of the above)

  i. ℹ️  System Information
  0. 🚪 Exit
```

### 🖼️ Screenshot

<p align="center">
  <img src="assets/screenshots/main-menu.png" alt="Main menu wp-setup" width="860">
</p>

<p align="center">
  <em>Main menu — sinkron dengan script (v1.0.1)</em>
</p>

| Menu | Screenshot |
|------|------------|
| 🔐 Security Setup | <img src="assets/screenshots/security-menu.png" alt="Security menu" width="380"> |
| 📝 Add WordPress Site | <img src="assets/screenshots/add-wordpress-site.png" alt="Add WordPress Site flow" width="380"> |

### Urutan Instalasi yang Direkomendasikan

| Step | Menu | Deskripsi |
|------|------|-----------|
| 1 | `1` | Setup timezone, update packages, firewall, fail2ban |
| 2 | `2` | Install NGINX, PHP, MariaDB, Certbot, WP-CLI |
| 3 | `3` | Tambah WordPress site (bisa diulang untuk multi-site) |
| 4 | `4` | Install Redis + konfigurasi WP Super Cache |
| 5 | `5` | Setup cron untuk WordPress site |

> **Tip**: Pilih `6` untuk menjalankan step 1-2 sekaligus, lalu lanjut manual ke step 3-5.

---

## 🔧 Komponen yang Diinstall

### Security (Menu 1)
- Timezone configuration
- System packages update
- UFW Firewall (allow SSH, HTTP, HTTPS)
- Fail2ban (brute-force protection)

### Webserver Stack (Menu 2)
- NGINX (dari PPA ondrej/nginx)
- PHP 8.3-FPM + extensions
- MariaDB
- Certbot (Let's Encrypt SSL)
- WP-CLI

### Per-Site Setup (Menu 3)
- Linux user per-site
- PHP-FPM pool per-site
- NGINX virtual host dengan SSL
- Database + user
- WordPress installation

### Caching (Menu 4)
- Redis Server
- NGINX rules untuk WP Super Cache

---

## 📁 Struktur

```
scripts/
├── vps-setup.sh          # Script utama (menu interaktif)
├── install.sh            # One-liner installer
├── lib/                  # Library per topik
│   ├── colors.sh
│   ├── helpers.sh
│   ├── vps-security.sh
│   ├── webserver.sh
│   ├── wordpress.sh
│   └── caching.sh
├── templates/            # Template konfigurasi
│   ├── nginx.conf
│   ├── nginx-site.conf
│   ├── phpfpm-pool.conf
│   └── wsc.conf
└── tests/                # Unit tests (BATS)

docs/                     # Panduan manual step-by-step
├── 02-setup-and-secure-vps/
├── 03-install-webserver/
├── 04-add-wordpress-site/
├── 05-caching/
├── 06-cron-and-backup/
└── workshop-x-files/     # File konfigurasi mentah dari workshop

site/                     # Landing page statis (HTML + CSS, tanpa build step)
├── index.html
├── style.css
├── wrangler.jsonc        # Config deploy Cloudflare Workers assets
└── assets/               # Logo, ikon, screenshot, maskot
```

### 🌐 Landing Page

Landing page statis ada di [`site/`](site/) — cukup buka `site/index.html` atau serve dengan `python3 -m http.server` di folder tersebut. Untuk deploy ke Cloudflare Workers (custom domain `wp-deploy.aguss.id`), sesuaikan `name` dan `routes` di `site/wrangler.jsonc` lalu jalankan `npx wrangler deploy` dari folder `site/`.

Layout website yang dihasilkan:

```
/home/{username}/{domain}/
├── public/          # WordPress files
└── logs/
    ├── access.log
    └── error.log
```

---

## 🧪 Development & Testing

```bash
# Lint
shellcheck -S warning scripts/*.sh scripts/lib/*.sh

# Unit tests — butuh BATS (https://bats-core.readthedocs.io/)
cd scripts/tests && ./run_tests.sh
# atau: bats scripts/tests/test_*.bats
```

CI (GitHub Actions) menjalankan shellcheck dan semua unit test di setiap push/PR ke `main`.

Mau ikut kontribusi? Baca [CONTRIBUTING.md](CONTRIBUTING.md).

---

## 📚 Dokumentasi Lengkap

Panduan manual step-by-step ada di folder [`docs/`](docs/):

- `docs/02-setup-and-secure-vps/` — Setup keamanan VPS
- `docs/03-install-webserver/` — Install LEMP stack
- `docs/04-add-wordpress-site/` — Menambah site WordPress
- `docs/05-caching/` — Setup caching
- `docs/06-cron-and-backup/` — Setup cron

> Contoh domain `example.com`, IP `203.0.113.10`, dan password di dokumentasi adalah placeholder — ganti dengan milik Anda sendiri.

---

## 🤝 Credits

- Berawal dari materi **WPBogor Meetup-08** Workshop oleh [Akah Martono](https://github.com/agoesset)
- Semua [contributors](https://github.com/agoesset/wp-setup/graphs/contributors)

## 📄 License

[MIT](LICENSE)
