#!/bin/bash
set -euo pipefail

# =============================================================================
# deploy-bulk.sh — Deploy Netdata Agent ke banyak server target (Native)
# Jalankan dari SERVER PUSAT (parent Netdata)
# =============================================================================

FILE="${1:?Usage: ./deploy-bulk.sh <servers.txt>}"
PARENT_URL="${PARENT_URL:?Butuh export PARENT_URL=http://10.0.0.5:19999}"
API_KEY="${API_KEY:?Butuh export API_KEY=<api_key_parent>}"

if [ ! -f "$FILE" ]; then
  echo "❌ File $FILE tidak ditemukan."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVERS=$(grep -v '^#' "$FILE" | grep -v '^$')
TOTAL=$(echo "$SERVERS" | wc -l)
SUCCESS=0
FAILED=0

echo "=========================================="
echo "🔄 Bulk deploy Netdata Agent ke $TOTAL server"
echo "  Parent: $PARENT_URL"
echo "=========================================="

for ip in $SERVERS; do
  echo ""
  echo "🚀 Deploy ke $ip..."
  ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 "root@$ip" "bash -s" << ENDSSH
export PARENT_URL="$PARENT_URL"
export API_KEY="$API_KEY"

# Install dependency jika belum ada
command -v curl >/dev/null 2>&1 || apt-get install -y curl

# Ambil script install langsung
curl -fsSL "https://raw.githubusercontent.com/vanderstark/netdata-monolith/main/scripts/install-agent.sh" -o /tmp/install-agent.sh
chmod +x /tmp/install-agent.sh
/tmp/install-agent.sh "$PARENT_URL" "$API_KEY" "$ip"
ENDSSH
  if [ $? -eq 0 ]; then
    echo "  ✅ Berhasil → $ip"
    SUCCESS=$((SUCCESS+1))
  else
    echo "  ❌ Gagal → $ip"
    FAILED=$((FAILED+1))
  fi
done

echo ""
echo "=========================================="
echo "📊 Ringkasan Deploy"
echo "=========================================="
echo "  Total   : $TOTAL"
echo "  Berhasil: $SUCCESS"
echo "  Gagal   : $FAILED"
echo "=========================================="