#!/bin/bash
set -euo pipefail

# =============================================================================
# setup-netdata.sh — Install Netdata (Native/Monolith) — Ubuntu 24.04
# Menggunakan installer resmi Netdata (kickstart.sh)
# =============================================================================

echo "=========================================="
echo "🚀 Setup Netdata (Native/Monolith)"
echo "=========================================="

# 1. (Opsional) Claim ke Netdata Cloud
CLAIM_ARGS=""
read -p "🔑 Pasang ke Netdata Cloud? Butuh Claim Token + Room [y/N]: " yn
case $yn in
  [Yy])
    read -p "  Claim Token: " TOKEN
    read -p "  Claim Rooms (ID room, pisah koma jika >1): " ROOMS
    CLAIM_ARGS="--claim-token $TOKEN --claim-rooms $ROOMS --claim-url https://app.netdata.cloud"
    echo "  ✅ Akan claim ke Netdata Cloud saat install"
    ;;
  *)
    echo "  ⏭️ Skip cloud — akses langsung via localhost:19999"
    ;;
esac

# 2. Jalankan installer resmi Netdata
echo "⏳ Menjalankan Netdata kickstart installer..."
curl -SsL https://get.netdata.cloud/kickstart.sh -o /tmp/netdata-kickstart.sh
sh /tmp/netdata-kickstart.sh --non-interactive --stable-channel $CLAIM_ARGS

# 3. Verifikasi
echo "⏳ Menunggu Netdata siap..."
for i in $(seq 1 20); do
  if curl -sf "http://localhost:19999/api/v1/info" >/dev/null 2>&1; then
    echo "  ✅ Netdata siap di :19999"
    break
  fi
  sleep 2
done

echo ""
echo "=========================================="
echo "🎉 Netdata (Native) Siap!"
echo "=========================================="
echo "  🌐 UI: http://localhost:19999"
echo "  Cek status: sudo systemctl status netdata"
echo "  Cek log   : sudo journalctl -u netdata -f"
echo ""
echo "  Buka firewall: sudo ufw allow 19999/tcp"
echo "=========================================="