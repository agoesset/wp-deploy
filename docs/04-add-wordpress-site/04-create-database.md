# Create Database for Site

## Access MariaDB
Log in to the MariaDB database server.
```bash
sudo mariadb -u root -p
```
masukkan password yang sudah dibuat sebelumnya


Create database:
```sql
CREATE DATABASE example_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_520_ci;
```

Create user:
```sql
CREATE USER 'example_user'@'localhost' IDENTIFIED BY 'GantiDenganPasswordKuat';
```

Grant privilege:
```sql
GRANT ALL PRIVILEGES ON example_db.* TO 'example_user'@'localhost';
```

FLush/refresh privileges:
```sql
FLUSH PRIVILEGES;
```

Keluar dari MariaDB
```sql
exit;
```