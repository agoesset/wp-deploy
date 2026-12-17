# Contributing to wp-deploy

Terima kasih sudah mau ikut kontribusi! Repo ini adalah script bash untuk setup VPS WordPress hosting. Semua kontribusi welcome: bug report, dokumentasi, perbaikan script, atau fitur baru.

## Bahasa

Dokumentasi boleh Bahasa Indonesia (seperti dokumen lain di repo ini). Kode: komentar dan nama fungsi pakai bahasa Inggris.

## Cara kontribusi

1. Fork repo lalu clone fork kamu
2. Buat branch dari `main`: `git checkout -b feat/nama-fitur` atau `fix/nama-bug`
3. Commit dengan pesan yang jelas (disarankan [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `chore:`, `test:`)
4. Push ke fork kamu dan buka Pull Request ke `main`

## Development

```bash
# Clone
git clone https://github.com/agoesset/wp-deploy.git
cd wp-deploy

# Install tools (macOS)
brew install shellcheck bats-core

# Install tools (Ubuntu/Debian)
sudo apt-get install -y shellcheck bats
```

### Lint

```bash
shellcheck -S warning scripts/*.sh scripts/lib/*.sh
```

CI menjalankan shellcheck dengan level `warning` — pastikan tidak ada warning baru yang muncul.

### Test

```bash
cd scripts/tests
./run_tests.sh
```

Atau langsung: `bats scripts/tests/test_*.bats`

Test ditulis dengan [BATS](https://bats-core.readthedocs.io/). Kalau menambah fungsi di `scripts/lib/*.sh`, tambahkan juga test di `scripts/tests/test_<nama>.bats`.

### Template & library

- `scripts/lib/` — library per topik (`colors`, `helpers`, `vps-security`, `webserver`, `wordpress`, `caching`)
- `scripts/templates/` — template config (NGINX, PHP-FPM pool, WP Super Cache)
- `scripts/tests/` — unit tests
- `docs/` — panduan manual step-by-step

Kalau menambah library baru, jangan lupa `source` di `scripts/vps-setup.sh` dan tambahkan ke daftar download di `scripts/install.sh` serta README.

## Aturan penting

- **Jangan commit secret**: IP VPS asli, password, private key, atau domain pribadi. Pakai domain contoh `example.com` dan IP dokumentasi `203.0.113.10`.
- Script harus idempoten dan aman dijalankan ulang — selalu cek file/service ada sebelum menimpa.
- Semua interaksi user lewat helper di `scripts/lib/helpers.sh` (`info`, `success`, `warning`, `error`, `input_prompt`, dst).
- Jangan ubah file di luar scope PR.

## Melaporkan bug

Buka Issue dengan template bug report — sertakan langkah reproduksi, output yang diharapkan vs yang terjadi, dan info OS (mis. output `lsb_release -a`).

## License

Dengan berkontribusi, kamu setuju kontribusimu dilisensikan di bawah [MIT License](LICENSE).
