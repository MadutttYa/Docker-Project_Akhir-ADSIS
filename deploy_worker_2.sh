#!/bin/bash

echo "=== Membuat direktori untuk custom HTML ==="
mkdir -p ~/nginx-web

echo "=== Membuat halaman custom Worker 2 ==="
cat > ~/nginx-web/index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
  <title>Worker 2</title>
</head>
<body>
  <h1>Hello from Worker 2</h1>
  <p>Hostname: worker2</p>
  <p>IP: 192.168.64.6</p>
</body>
</html>
EOF

echo "=== Menjalankan container Nginx ==="
docker run -d \
  --name nginx-worker2 \
  --restart always \
  -p 80:80 \
  -v ~/nginx-web:/usr/share/nginx/html:ro \
  nginx:latest

echo "=== Verifikasi container berjalan ==="
docker ps

echo ""
echo "✅ Nginx container Worker 2 berhasil dijalankan!"
echo "🌐 Cek di browser atau curl: http://192.168.64.6"