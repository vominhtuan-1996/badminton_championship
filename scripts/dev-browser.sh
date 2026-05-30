#!/bin/bash
# ─────────────────────────────────────────────────────────────────────────────
# dev-browser.sh — Khởi động Flutter web + tự động mở Chrome DevTools
# Usage: ./scripts/dev-browser.sh
# ─────────────────────────────────────────────────────────────────────────────

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
APP_DIR="$ROOT_DIR/clients/mobile_app"
OUTPUT_FILE="/tmp/flutter_dev_$$.txt"

# Colors
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

cleanup() {
  echo ""
  echo -e "${YELLOW}Dừng Flutter...${NC}"
  kill "$FLUTTER_PID" 2>/dev/null || true
  rm -f "$OUTPUT_FILE"
  exit 0
}
trap cleanup INT TERM

echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${CYAN}  OPEN SMASH — Flutter Web DevTools             ${NC}"
echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Kiểm tra fvm
if command -v fvm &>/dev/null; then
  FLUTTER_CMD="fvm flutter"
else
  FLUTTER_CMD="flutter"
fi

echo -e "→ Flutter command: ${GREEN}$FLUTTER_CMD${NC}"
echo -e "→ Project: ${GREEN}$APP_DIR${NC}"
echo ""

# Chạy flutter ở background
cd "$APP_DIR"
$FLUTTER_CMD run -d chrome --web-port=3000 2>&1 | tee "$OUTPUT_FILE" &
FLUTTER_PID=$!

echo -e "${YELLOW}⏳ Đang build... (tối đa 90 giây)${NC}"
echo ""

# Chờ URLs xuất hiện
APP_URL=""
DEVTOOLS_URL=""
VM_URL=""

for i in $(seq 1 90); do
  sleep 1

  APP_URL=$(grep -o 'http://localhost:[0-9]*[^ ]*' "$OUTPUT_FILE" 2>/dev/null | head -1)
  DEVTOOLS_URL=$(grep -o 'http://127\.0\.0\.1:[0-9]*?uri=http[^ ]*' "$OUTPUT_FILE" 2>/dev/null | head -1)
  VM_URL=$(grep -o 'http://127\.0\.0\.1:[0-9]*/[A-Za-z0-9_-]*=' "$OUTPUT_FILE" 2>/dev/null | head -1)

  # Hiển thị progress
  printf "\r  Chờ... %ds" "$i"

  if [ -n "$DEVTOOLS_URL" ]; then
    break
  fi
done

echo ""
echo ""

if [ -z "$DEVTOOLS_URL" ]; then
  echo -e "${YELLOW}⚠ DevTools URL không xuất hiện sau 90 giây.${NC}"
  echo -e "  Kiểm tra output bên dưới:"
  tail -20 "$OUTPUT_FILE"
else
  echo -e "${GREEN}✓ App đã sẵn sàng!${NC}"
  echo ""
  echo -e "  ${CYAN}App URL      :${NC} $APP_URL"
  echo -e "  ${CYAN}DevTools URL :${NC} $DEVTOOLS_URL"
  echo -e "  ${CYAN}VM Service   :${NC} $VM_URL"
  echo ""
  echo -e "${YELLOW}Đang mở Chrome...${NC}"

  # Mở app và DevTools
  open -a "Google Chrome" "$APP_URL" 2>/dev/null || open "$APP_URL" || true
  sleep 1
  open "$DEVTOOLS_URL" 2>/dev/null || true

  echo ""
  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "  Lệnh hot reload:"
  echo -e "  ${GREEN}r${NC} = Hot Reload    ${GREEN}R${NC} = Hot Restart"
  echo -e "  ${GREEN}q${NC} = Quit          ${GREEN}h${NC} = Help"
  echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
fi

# Giữ process sống và forward output
echo ""
wait "$FLUTTER_PID"
