# Configure SSL & nginx for Site

## Get SSL certificate
Sebelum request certificate pastikan A record pada domain sudah diarahkan ke IP VPS
Buat sertifikat let's encrypt:
```bash
sudo certbot --nginx certonly -d example.com -d www.example.com
```


## Add nginx config for site
Buat konfigurasi nginx untuk website yang ingin dibuat:
```bash
sudo nano /etc/nginx/sites-available/example.com
```

Isi dengan konfigurasi berikut:
```ssh_config
server {
    listen 443 ssl;
    listen [::]:443 ssl;
    http2 on;

    server_name www.example.com;

    ssl_certificate /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

    access_log /home/example/example.com/logs/access.log;
    error_log /home/example/example.com/logs/error.log;

    root /home/example/example.com/public/;
    index index.php;

    location / {
        try_files $uri $uri/ /index.php?$args;
    }
    
    location ~ \.php$ {
        try_files $uri =404;
        fastcgi_split_path_info ^(.+\.php)(/.+)$;
        fastcgi_pass unix:/run/php/php-example.sock;
        fastcgi_index index.php;
        include fastcgi.conf;
    }
}

server {
    listen 443 ssl;
    listen [::]:443 ssl;
    http2 on;

    server_name example.com;

    ssl_certificate /etc/letsencrypt/live/example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/example.com/privkey.pem;

    return 301 https://www.example.com$request_uri;
}

server {
    listen 80;
    listen [::]:80;

    server_name example.com www.example.com;

    return 301 https://www.example.com$request_uri;
}
```


Buat symlink ke sites-enabled
```bash
sudo ln -s /etc/nginx/sites-available/example.com /etc/nginx/sites-enabled/example.com
```

## Restart nginx
Periksa apakah konfigurasi yang kita ubah aman:
```bash
sudo nginx -t
```
Jika aman, restart:
```bash
sudo service nginx restart
```