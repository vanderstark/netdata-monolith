#!/bin/bash
set -euo pipefail

# =============================================================================
# install-agent.sh — Connect server target ke Netdata PARENT (Native/monolith)
# Jalankan di setiap server TARGET (bukan di server pusat).
# Digunakan installer resmi Netdata kickstart + stream config.
# =============================================================================

PARENT_URL="${PARENT_URL:?Usage: PARENT_URL=http://10.0.0.5:19999 ./install-agent.sh <PARENT_URL> <API_KEY> <TARGET_IP>}"
API_KEY="${API_KEY:?Butuh API_KEY dari parent}"
IP_TARGET="${1:-$(hostname -I 2>/dev/null | awk '{print $1}')}"

echo "=========================================="
echo "🚀 Install Netdata Agent (Native/Monolith)"
echo "  Target IP : $IP_TARGET"
echo "  Parent    : $PARENT_URL"
echo "=========================================="

# 1. (Opsional) Hapus Netdata lama jika sudah ada
if systemctl is-active netdata >/dev/null 2>&1; then
  echo "⚠️ Netdata sudah terpasang — update config streaming saja."
else
  # Install Netdata via kickstart (resmi)
  echo "⏳ Install Netdata native..."
  curl -SsL https://get.netdata.cloud/kickstart.sh -o /tmp/netdata-kickstart.sh
  sh /tmp/netdata-kickstart.sh --non-interactive --no-updates
fi

# 2. Buat / update stream config
STREAM_CONF="/etc/netdata/stream.conf"
sudo mkdir -p /etc/netdata
cat > "$STREAM_CONF" << EOF
[stream]
  enabled = yes
  destination = ${PARENT_URL#http://}
  api key = $API_KEY
  timeout seconds = 60
  default port = 19999
  send as = $IP_TARGET
EOF

sudo chown -R netdata:netdata "$STREAM_CONF"

# 3. Restart & sync config ke parent
sudo netdataconfig config set 'health' 'enabled' 'no' 2>/dev/null || true
sudo systemctl restart netdata || (
  echo "  ⚠️ Restart via service gagal — coba kill + start:"
  sudo pkill netdata 2>/dev/null || true
  sudo /opt/netdata/netdata -D
)

echo ""
echo "  ✅ Netdata agent terpasang & streaming ke $PARENT_URL"
echo "🔍 Cek di parent (http://$PARENT_URL) → Node list → lihat $IP_TARGET"