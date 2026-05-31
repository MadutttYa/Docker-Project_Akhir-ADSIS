#!/bin/bash

echo "=== Verifikasi Docker dan Nginx di semua worker ==="
echo ""

WORKERS=("worker1:192.168.64.5" "worker2:192.168.64.6" "worker3:192.168.64.7")

for WORKER in "${WORKERS[@]}"; do
  NAME=$(echo $WORKER | cut -d: -f1)
  IP=$(echo $WORKER | cut -d: -f2)

  echo "--- Mengecek $NAME ($IP) ---"

  echo "[1] Status Docker service:"
  ssh anne-admin@$IP "sudo systemctl is-active docker"

  echo "[2] Container yang berjalan:"
  ssh anne-admin@$IP "docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}'"

  echo "[3] Response HTTP:"
  RESPONSE=$(curl -s --max-time 5 http://$IP)
  if echo "$RESPONSE" | grep -q "Hello from"; then
    echo "✅ $NAME merespons dengan benar!"
    echo "$RESPONSE" | grep "<h1>"
  else
    echo "❌ $NAME tidak merespons atau halaman tidak sesuai!"
  fi

  echo ""
done

echo "=== Verifikasi selesai ==="
echo "Kalau semua ✅, bagian Docker siap diserahkan ke tim Ansible dan Load Balancer."