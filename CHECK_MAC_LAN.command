#!/bin/bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

for p in /opt/homebrew/bin /opt/homebrew/sbin /usr/local/bin /Library/Frameworks/Python.framework/Versions/Current/bin; do
  if [ -d "$p" ]; then
    case ":$PATH:" in
      *":$p:"*) ;;
      *) PATH="$p:$PATH" ;;
    esac
  fi
done
export PATH

echo "==============================================================="
echo "        RIOX TERMINAL — macOS Environment & LAN Check"
echo "==============================================================="
echo ""

echo "macOS:    $(sw_vers -productName 2>/dev/null || echo macOS) $(sw_vers -productVersion 2>/dev/null || true) ($(uname -m))"

# Python check
PYTHON_BIN=""
for candidate in python3.13 python3.12 python3.11 python3 /opt/homebrew/bin/python3 /usr/local/bin/python3; do
  if command -v "$candidate" >/dev/null 2>&1; then
    if "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)' >/dev/null 2>&1; then
      PYTHON_BIN="$(command -v "$candidate")"
      break
    fi
  fi
done
if [ -n "$PYTHON_BIN" ]; then
  echo "Python:   OK — $("$PYTHON_BIN" --version) ($PYTHON_BIN)"
else
  echo "Python:   MISSING (need 3.11+) — run: brew install python@3.12"
fi

# Node check
if command -v node >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
  echo "Node/npm: OK — $(node --version) / npm $(npm --version)"
else
  echo "Node/npm: MISSING — run: brew install node"
fi

# Xcode CLT check (needed only if pip compiles wheels)
if xcode-select -p >/dev/null 2>&1; then
  echo "Xcode CLT: OK — $(xcode-select -p)"
else
  echo "Xcode CLT: Not installed (optional; run 'xcode-select --install' if pip build fails)"
fi

echo ""
echo "--- Network & Private LAN ---"
FOUND_IP=0
for iface in en0 en1 en2 en3; do
  ip="$(ipconfig getifaddr "$iface" 2>/dev/null || true)"
  if [ -n "$ip" ]; then
    echo "Interface $iface IPv4: $ip  ->  http://$ip:3000"
    FOUND_IP=1
  fi
done
if [ "$FOUND_IP" -eq 0 ]; then
  echo "No active Wi-Fi/Ethernet IPv4 address found on en0-en3."
fi

BONJOUR_HOST="$(scutil --get LocalHostName 2>/dev/null || true)"
if [ -n "$BONJOUR_HOST" ]; then
  echo "Bonjour hostname:    ${BONJOUR_HOST}.local  ->  http://${BONJOUR_HOST}.local:3000"
fi

echo ""
echo "--- macOS Firewall ---"
FW_BIN="/usr/libexec/ApplicationFirewall/socketfilterfw"
if [ -x "$FW_BIN" ]; then
  "$FW_BIN" --getglobalstate 2>/dev/null || true
  "$FW_BIN" --getstealthmode 2>/dev/null || true
  echo ""
  echo "Note: macOS uses Application Firewall (not port rules like Windows)."
  echo "If Firewall is enabled, click 'Allow' when macOS asks about python3/node,"
  echo "or manage it in System Settings -> Network -> Firewall -> Options."
  echo "Stealth Mode should be OFF if other devices on your LAN cannot reach this Mac."
fi

echo ""
echo "--- Ports 3000 & 8000 ---"
if command -v lsof >/dev/null 2>&1; then
  P3000="$(lsof -nP -iTCP:3000 -sTCP:LISTEN 2>/dev/null || true)"
  P8000="$(lsof -nP -iTCP:8000 -sTCP:LISTEN 2>/dev/null || true)"
  if [ -n "$P3000" ]; then
    echo "Port 3000 in use:"
    echo "$P3000"
  else
    echo "Port 3000: free"
  fi
  if [ -n "$P8000" ]; then
    echo "Port 8000 in use:"
    echo "$P8000"
  else
    echo "Port 8000: free"
  fi
fi

echo ""
read -r -p "Press Enter to close..." _
