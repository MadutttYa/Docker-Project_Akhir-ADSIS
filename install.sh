#!/bin/bash

echo "=== Menghapus versi Docker lama (Jika ada) ==="
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc | cut -f1)

echo "=== Updating Package Lists ==="
sudo apt update

echo "=== Menambahkan GPG Key Docker ==="
sudo apt -y install ca-certificates curl gnupg lsb-release
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo "=== Menambahkan repository Docker ke apt lists ==="
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update

echo "=== Installing Docker ==="
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "=== Menjalankan Docker ==="
sudo systemctl enable docker
sudo systemctl start docker

echo "=== Tambahkan user ke group docker ==="
sudo usermod -aG docker $USER

echo "=== Verifikasi instalasi ==="
docker --version

echo ""
echo "✅ Docker berhasil diinstall!"
echo "⚠️  Logout dan login ulang agar group docker aktif."

echo "INSTALASI SELESAI, CEK DOCKER SUDAH TERINSTAL ATAU BELUM DENGAN MENJALANKAN PERINTAH DI BAWAH"
echo "sudo systemctl status docker"