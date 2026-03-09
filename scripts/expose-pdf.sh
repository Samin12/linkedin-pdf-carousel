#!/bin/bash
# expose-pdf.sh - Temporarily expose a local PDF via cloudflared tunnel
# Usage: ./expose-pdf.sh /path/to/carousel.pdf
# Returns the public URL for use with Vista Social

set -e

PDF_PATH="$1"
PORT="${2:-8765}"

if [ -z "$PDF_PATH" ]; then
  echo "Usage: $0 /path/to/carousel.pdf [port]"
  exit 1
fi

if [ ! -f "$PDF_PATH" ]; then
  echo "Error: File not found: $PDF_PATH"
  exit 1
fi

PDF_DIR=$(dirname "$PDF_PATH")
PDF_NAME=$(basename "$PDF_PATH")

# Start local HTTP server
echo "Starting HTTP server on port $PORT..."
cd "$PDF_DIR"
python3 -m http.server "$PORT" &>/dev/null &
HTTP_PID=$!

# Verify server is running
sleep 1
if ! curl -s "http://localhost:$PORT/$PDF_NAME" -o /dev/null; then
  echo "Error: HTTP server failed to start"
  kill $HTTP_PID 2>/dev/null
  exit 1
fi

# Start cloudflared tunnel
echo "Starting cloudflared tunnel..."
TUNNEL_LOG=$(mktemp)
cloudflared tunnel --url "http://localhost:$PORT" 2>"$TUNNEL_LOG" &
CF_PID=$!

# Wait for tunnel URL
for i in $(seq 1 15); do
  TUNNEL_URL=$(grep -o 'https://[a-z-]*\.trycloudflare\.com' "$TUNNEL_LOG" 2>/dev/null | head -1)
  if [ -n "$TUNNEL_URL" ]; then
    break
  fi
  sleep 1
done

if [ -z "$TUNNEL_URL" ]; then
  echo "Error: Failed to get tunnel URL"
  kill $HTTP_PID $CF_PID 2>/dev/null
  rm -f "$TUNNEL_LOG"
  exit 1
fi

PUBLIC_URL="$TUNNEL_URL/$PDF_NAME"
echo ""
echo "PDF is publicly accessible at:"
echo "$PUBLIC_URL"
echo ""
echo "Press Ctrl+C to stop the tunnel and server"
echo "PIDs: HTTP=$HTTP_PID, Cloudflared=$CF_PID"

# Cleanup on exit
cleanup() {
  echo "Shutting down..."
  kill $HTTP_PID $CF_PID 2>/dev/null
  rm -f "$TUNNEL_LOG"
}
trap cleanup EXIT INT TERM

# Keep running
wait
