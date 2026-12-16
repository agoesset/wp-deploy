# Login & Setup Timezone

## Login

Login dengan SSH Key:
```bash
ssh -i ~/.ssh/mykey.pem ubuntu@203.0.113.10
```

Login tanpa SSH Key:
```bash
ssh ubuntu@203.0.113.10
```
Ganti _mykey.pem_ dengan file SSH key  
Ganti _ubuntu_ dengan user  
Ganti _203.0.113.10_ dengan IP VPS (contoh IP dokumentasi)  

## Setup Timezone
Menyesuaikan waktu server dengan timezone kita:
```bash
sudo dpkg-reconfigure tzdata
```

