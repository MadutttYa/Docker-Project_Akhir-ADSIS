#!/bin/bash

echo "=== Membuat direktori untuk custom HTML ==="
mkdir -p ~/nginx-web

echo "=== Membuat halaman custom Worker 1 ==="
cat > ~/nginx-web/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
  <title>Worker 1</title>
</head>
<body>
  <h1>Hello from Worker 1</h1>
  <p>Hostname: worker1</p>
  <p>IP: 192.168.64.5</p>
</body>
</html>
EOF

echo "=== Menjalankan container Nginx ==="
docker run -d \
  --name nginx-worker1 \
  --restart always \
  -p 80:80 \
  -v ~/nginx-web:/usr/share/nginx/html:ro \
  nginx:latest

echo "=== Verifikasi container berjalan ==="
docker ps

echo ""
echo "✅ Nginx container Worker 1 berhasil dijalankan!"
echo "🌐 Cek di browser atau curl: http://192.168.64.5"