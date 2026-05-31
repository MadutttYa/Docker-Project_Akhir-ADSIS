# Docker Setup — Nginx Worker Nodes
Bagian ini mencakup instalasi Docker dan deployment container Nginx di tiga worker node sebagai bagian dari sistem High Availability Web Server.

---

## Arsitektur

```
[Browser / curl]
      |
      ▼
[MASTER - 192.168.64.3]  ← Load Balancer + Ansible Controller
      |
      | round robin
   ┌──┴──────────┬──────────┐
   ▼             ▼          ▼
[worker1]    [worker2]  [worker3]
192.168.64.5  .64.6      .64.7
  Docker        Docker     Docker
  Nginx         Nginx      Nginx
  Container     Container  Container
```

---

## Informasi Node

| Node | Hostname | IP | User |
|---|---|---|---|
| Master / Load Balancer | master | 192.168.64.3 | anne-admin |
| Worker 1 | worker1 | 192.168.64.5 | anne-admin |
| Worker 2 | worker2 | 192.168.64.6 | anne-admin |
| Worker 3 | worker3 | 192.168.64.7 | anne-admin |

---

## Struktur File

```
docker-setup/
├── install.sh           # Install Docker di worker
├── deploy_worker_1.sh   # Deploy Nginx container di worker1
├── deploy_worker_2.sh   # Deploy Nginx container di worker2
├── deploy_worker_3.sh   # Deploy Nginx container di worker3
└── verify.sh            # Verifikasi semua worker dari master
```

---

## Langkah-langkah

### 1. Copy folder ke master

Dari laptop yang memiliki VM, (setelah menginstal ZIP/clone repository ini) jalankan perintah berikut di terminal laptop:

```bash
scp -r docker-setup/ anne-admin@192.168.64.3:~/
```

Verifikasi file sudah masuk ke master:

```bash
ssh anne-admin@192.168.64.3
ls ~/docker-setup
```

Harusnya muncul semua file script.

---

### 2. Beri izin eksekusi semua script

Masih di dalam master:

```bash
cd ~/docker-setup
chmod +x *.sh
```

---

### 3. Distribusi script install ke tiap worker

Dari master, SCP script install ke ketiga worker:

```bash
scp ~/docker-setup/install.sh anne-admin@worker1:~/
scp ~/docker-setup/install.sh anne-admin@worker2:~/
scp ~/docker-setup/install.sh anne-admin@worker3:~/
```

---

### 4. Install Docker di tiap worker

SSH ke tiap worker dan jalankan script instalasi:

```bash
# Worker 1
ssh anne-admin@worker1
chmod +x ~/install.sh
bash ~/install.sh
exit

# Worker 2
ssh anne-admin@worker2
chmod +x ~/install.sh
bash ~/install.sh
exit

# Worker 3
ssh anne-admin@worker3
chmod +x ~/install.sh
bash ~/install.sh
exit
```

> ⚠️ Setelah install selesai di tiap worker, **logout dan login ulang** agar group docker aktif:
> ```bash
> exit
> ssh anne-admin@worker1
> docker ps  # harusnya tidak error
> ```

---

### 5. Distribusi script deploy ke tiap worker

Dari master, SCP script deploy ke masing-masing worker:

```bash
scp ~/docker-setup/deploy_worker_1.sh anne-admin@worker1:~/
scp ~/docker-setup/deploy_worker_2.sh anne-admin@worker2:~/
scp ~/docker-setup/deploy_worker_3.sh anne-admin@worker3:~/
```

> ⚠️ Pastikan script yang dikirim sesuai dengan workernya:
> - `deploy_worker_1.sh` → worker1
> - `deploy_worker_2.sh` → worker2
> - `deploy_worker_3.sh` → worker3

---

### 6. Deploy Nginx container di tiap worker

SSH ke tiap worker dan jalankan script deploy:

```bash
# Worker 1
ssh anne-admin@worker1
chmod +x ~/deploy_worker_1.sh
bash ~/deploy_worker_1.sh
exit

# Worker 2
ssh anne-admin@worker2
chmod +x ~/deploy_worker_2.sh
bash ~/deploy_worker_2.sh
exit

# Worker 3
ssh anne-admin@worker3
chmod +x ~/deploy_worker_3.sh
bash ~/deploy_worker_3.sh
exit
```

---

### 7. Verifikasi dari master

Kembali ke master, jalankan script verifikasi:

```bash
bash ~/docker-setup/verify.sh
```

Output yang diharapkan:

```
--- Mengecek worker1 (192.168.64.5) ---
[1] Status Docker service: active
[2] Container yang berjalan:
NAMES           STATUS          PORTS
nginx-worker1   Up X minutes    0.0.0.0:80->80/tcp
[3] Response HTTP:
✅ worker1 merespons dengan benar!
  <h1>Hello from Worker 1</h1>

--- Mengecek worker2 (192.168.64.6) ---
[1] Status Docker service: active
[2] Container yang berjalan:
NAMES           STATUS          PORTS
nginx-worker2   Up X minutes    0.0.0.0:80->80/tcp
[3] Response HTTP:
✅ worker2 merespons dengan benar!
  <h1>Hello from Worker 2</h1>

--- Mengecek worker3 (192.168.64.7) ---
[1] Status Docker service: active
[2] Container yang berjalan:
NAMES           STATUS          PORTS
nginx-worker3   Up X minutes    0.0.0.0:80->80/tcp
[3] Response HTTP:
✅ worker3 merespons dengan benar!
  <h1>Hello from Worker 3</h1>

=== Verifikasi selesai ===
Kalau semua ✅, bagian Docker siap diserahkan ke tim Ansible dan Load Balancer.
```

---

## Troubleshooting

### Permission denied saat jalankan docker

```bash
# Pastikan user sudah di group docker
groups $USER

# Kalau belum ada 'docker'
sudo usermod -aG docker $USER
# Logout dan login ulang
```

### Container gagal start

```bash
# Cek log container
docker logs nginx-worker1

# Cek apakah port 80 sudah dipakai
sudo lsof -i :80
```

### Nginx tidak bisa diakses dari master

```bash
# Cek status firewall di worker
sudo ufw status

# Kalau aktif, buka port 80
sudo ufw allow 80/tcp
```

### Docker service tidak aktif setelah reboot

```bash
sudo systemctl enable docker
sudo systemctl start docker
```

---

## Checklist Serah Terima ke Tim

Pastikan semua item ini terpenuhi sebelum memberi tahu tim Ansible dan Load Balancer bahwa backend sudah siap:

| Item | Status |
|---|---|
| Docker terinstall di worker1 | ☐ |
| Docker terinstall di worker2 | ☐ |
| Docker terinstall di worker3 | ☐ |
| Container Nginx berjalan di port 80, worker1 | ☐ |
| Container Nginx berjalan di port 80, worker2 | ☐ |
| Container Nginx berjalan di port 80, worker3 | ☐ |
| Custom halaman per worker aktif | ☐ |
| `--restart always` sudah dipasang | ☐ |
| `curl` dari master ke semua worker berhasil | ☐ |
| `verify.sh` semua output ✅ | ☐ |

---

