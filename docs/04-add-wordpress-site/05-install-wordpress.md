# Install WordPress Menggunakan WP-CLI

## Ganti user dan pindah ke folder WordPress
Ganti user dengan pemilik website
```bash
sudo su example
```

Pindah ke folder website yang telah dibuat sebelumnya
```bash
cd /home/example/example.com/public
```


## Download WordPress
Download WordPress terbaru
```bash
wp core download
```

Download WordPress terbaru
```bash
wp core config --dbname=example_db --dbuser=example_user --dbpass='GantiDenganPasswordKuat'
```

Install WordPress
```bash
wp core install --skip-email --url=https://www.example.com --title='My WordPress Site' --admin_user=admin --admin_email=admin@example.com --admin_password='GantiDenganPasswordKuat'
```

Uninstall Plugin dan Theme yang tidak diperlukan
```bash
wp plugin delete akismet
wp plugin delete hello
wp theme delete twentytwentyfour
wp theme delete twentytwentythree
```