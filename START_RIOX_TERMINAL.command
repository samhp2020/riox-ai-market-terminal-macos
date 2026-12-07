#!/bin/bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# Ensure Homebrew, MacPorts, and official Python/Node framework paths are visible
# even when launched by double-clicking in Finder.
for p in /opt/homebrew/bin /opt/homebrew/sbin /usr/local/bin /Library/Frameworks/Python.framework/Versions/Current/bin; do
  if [ -d "$p" ]; then
    case ":$PATH:" in
      *":$p:"*) ;;
      *) PATH="$p:$PATH" ;;
    esac
  fi
done
if [ -d "$HOME/.nvm/versions/node" ]; then
  LATEST_NVM="$(ls -1 "$HOME/.nvm/versions/node" 2>/dev/null | sort -V | tail -n 1)"
  if [ -n "${LATEST_NVM:-}" ] && [ -d "$HOME/.nvm/versions/node/$LATEST_NVM/bin" ]; then
    PATH="$HOME/.nvm/versions/node/$LATEST_NVM/bin:$PATH"
  fi
fi
export PATH

pause_and_exit() {
  local code="${1:-1}"
  echo ""
  read -r -p "Press Enter to close this window..." _
  exit "$code"
}

# Remove macOS quarantine attribute if downloaded via browser/AirDrop
if command -v xattr >/dev/null 2>&1; then
  xattr -dr com.apple.quarantine "$SCRIPT_DIR" >/dev/null 2>&1 || true
fi

echo "==============================================================="
echo "             RIOX TERMINAL (macOS Edition)"
echo "==============================================================="
echo ""

# ---------------------------------------------------------------
# 1. Locate Python 3.11+
# ---------------------------------------------------------------
PYTHON_BIN=""
for candidate in python3.13 python3.12 python3.11 python3 /opt/homebrew/bin/python3 /usr/local/bin/python3; do
  if command -v "$candidate" >/dev/null 2>&1; then
    if "$candidate" -c 'import sys; raise SystemExit(0 if sys.version_info >= (3, 11) else 1)' >/dev/null 2>&1; then
      PYTHON_BIN="$(command -v "$candidate")"
      break
    fi
  fi
done

if [ -z "$PYTHON_BIN" ]; then
  echo "ERROR: Python 3.11 or newer was not found."
  echo ""
  echo "Install Python on macOS using Homebrew:"
  echo "  brew install python@3.12"
  echo "Or download the macOS installer from:"
  echo "  https://www.python.org/downloads/macos/"
  pause_and_exit 1
fi

echo "Python: $("$PYTHON_BIN" --version) ($PYTHON_BIN)"

# ---------------------------------------------------------------
# 2. Check Node.js and npm
# ---------------------------------------------------------------
if ! command -v node >/dev/null 2>&1 || ! command -v npm >/dev/null 2>&1; then
  echo ""
  echo "ERROR: Node.js / npm was not found."
  echo ""
  echo "Install Node.js LTS on macOS using Homebrew:"
  echo "  brew install node"
  echo "Or download the macOS installer from:"
  echo "  https://nodejs.org/"
  pause_and_exit 1
fi

echo "Node:   $(node --version) | npm: $(npm --version)"
echo ""

# ---------------------------------------------------------------
# 3. Check if ports 8000 or 3000 are already occupied
# ---------------------------------------------------------------
RUN_DIR="$SCRIPT_DIR/.riox-run"
LOG_DIR="$SCRIPT_DIR/.riox-logs"
mkdir -p "$RUN_DIR" "$LOG_DIR"

if command -v lsof >/dev/null 2>&1; then
  PORT8000_PID="$(lsof -tiTCP:8000 -sTCP:LISTEN 2>/dev/null | head -n 1 || true)"
  PORT3000_PID="$(lsof -tiTCP:3000 -sTCP:LISTEN 2>/dev/null | head -n 1 || true)"
  if [ -n "$PORT8000_PID" ] || [ -n "$PORT3000_PID" ]; then
    echo "Port 8000 or 3000 is already in use:"
    [ -n "$PORT8000_PID" ] && echo "  - Port 8000 -> PID $PORT8000_PID ($(ps -p "$PORT8000_PID" -o comm= 2>/dev/null || echo unknown))"
    [ -n "$PORT3000_PID" ] && echo "  - Port 3000 -> PID $PORT3000_PID ($(ps -p "$PORT3000_PID" -o comm= 2>/dev/null || echo unknown))"
    echo ""
    echo "If RioX is already running, double-click STOP_RIOX_TERMINAL.command first,"
    echo "or close the app using those ports and run this launcher again."
    pause_and_exit 1
  fi
fi

# ---------------------------------------------------------------
# 4. Create backend virtual environment automatically on first run
# ---------------------------------------------------------------
VENV_PY="$SCRIPT_DIR/backend/.venv/bin/python"
if [ ! -x "$VENV_PY" ]; then
  echo "[1/4] Creating Python virtual environment..."
  if ! "$PYTHON_BIN" -m venv "$SCRIPT_DIR/backend/.venv"; then
    echo ""
    echo "ERROR: Could not create the Python virtual environment."
    pause_and_exit 1
  fi
  echo "Virtual environment created."
  echo ""
fi

# ---------------------------------------------------------------
# 5. Install/update backend packages automatically on first run
# ---------------------------------------------------------------
REQ_FILE="$SCRIPT_DIR/backend/requirements.txt"
MARKER_FILE="$SCRIPT_DIR/backend/.venv/.installed"
REQ_STAMP="$(cksum "$REQ_FILE" | awk '{print $1 "-" $2}')"
INSTALLED_STAMP=""
if [ -f "$MARKER_FILE" ]; then
  INSTALLED_STAMP="$(cat "$MARKER_FILE" 2>/dev/null || true)"
fi

if [ "$REQ_STAMP" != "$INSTALLED_STAMP" ]; then
  echo "[2/4] Installing backend packages. This may take a few minutes..."
  if ! "$VENV_PY" -m pip install --upgrade pip; then
    echo ""
    echo "ERROR: Could not upgrade pip."
    pause_and_exit 1
  fi
  if ! "$VENV_PY" -m pip install -r "$REQ_FILE"; then
    echo ""
    echo "ERROR: Backend package installation failed."
    echo "Check your internet connection and run this launcher again."
    echo "If building a package failed, install Xcode Command Line Tools:"
    echo "  xcode-select --install"
    pause_and_exit 1
  fi
  printf '%s\n' "$REQ_STAMP" > "$MARKER_FILE"
  echo "Backend packages installed."
  echo ""
fi

# ---------------------------------------------------------------
# 6. Install frontend packages automatically on first run
# ---------------------------------------------------------------
if [ ! -d "$SCRIPT_DIR/frontend/node_modules/lightweight-charts" ] || [ ! -d "$SCRIPT_DIR/frontend/node_modules/next" ]; then
  echo "[3/4] Installing frontend packages. This may take a few minutes..."
  cd "$SCRIPT_DIR/frontend"
  if ! npm install; then
    echo ""
    echo "ERROR: npm install failed."
    echo "Check your internet connection and run this launcher again."
    pause_and_exit 1
  fi
  cd "$SCRIPT_DIR"
  echo "Frontend packages installed."
  echo ""
fi

# ---------------------------------------------------------------
# 7. Start services and handle clean shutdown
# ---------------------------------------------------------------
BACKEND_PID=""
FRONTEND_PID=""
CLEANED_UP=0

cleanup() {
  if [ "$CLEANED_UP" -eq 1 ]; then
    return
  fi
  CLEANED_UP=1
  echo ""
  echo "Stopping RioX Terminal..."
  if [ -n "$FRONTEND_PID" ] && kill -0 "$FRONTEND_PID" 2>/dev/null; then
    pkill -TERM -P "$FRONTEND_PID" 2>/dev/null || true
    kill -TERM "$FRONTEND_PID" 2>/dev/null || true
  fi
  if [ -n "$BACKEND_PID" ] && kill -0 "$BACKEND_PID" 2>/dev/null; then
    pkill -TERM -P "$BACKEND_PID" 2>/dev/null || true
    kill -TERM "$BACKEND_PID" 2>/dev/null || true
  fi
  sleep 1
  if [ -n "$FRONTEND_PID" ] && kill -0 "$FRONTEND_PID" 2>/dev/null; then
    kill -KILL "$FRONTEND_PID" 2>/dev/null || true
  fi
  if [ -n "$BACKEND_PID" ] && kill -0 "$BACKEND_PID" 2>/dev/null; then
    kill -KILL "$BACKEND_PID" 2>/dev/null || true
  fi
  rm -f "$RUN_DIR/backend.pid" "$RUN_DIR/frontend.pid"
  echo "RioX Terminal stopped."
}

trap cleanup INT TERM HUP EXIT

echo "[4/4] Starting RioX Terminal..."
echo ""

cd "$SCRIPT_DIR/backend"
"$VENV_PY" -m uvicorn app.main:app --host 0.0.0.0 --port 8000 > "$LOG_DIR/backend.log" 2>&1 &
BACKEND_PID=$!
echo "$BACKEND_PID" > "$RUN_DIR/backend.pid"

echo "Waiting for Backend (port 8000)..."
BACKEND_READY=0
i=0
while [ "$i" -lt 30 ]; do
  if ! kill -0 "$BACKEND_PID" 2>/dev/null; then
    echo ""
    echo "ERROR: Backend failed to start. Last lines from .riox-logs/backend.log:"
    tail -n 30 "$LOG_DIR/backend.log" || true
    pause_and_exit 1
  fi
  if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:8000/api/kite/status" >/dev/null 2>&1; then
    BACKEND_READY=1
    break
  fi
  sleep 0.5
  i=$((i + 1))
done
if [ "$BACKEND_READY" -eq 1 ]; then
  echo "Backend ready."
fi

cd "$SCRIPT_DIR/frontend"
npm run dev -- --hostname 0.0.0.0 > "$LOG_DIR/frontend.log" 2>&1 &
FRONTEND_PID=$!
echo "$FRONTEND_PID" > "$RUN_DIR/frontend.pid"

echo "Waiting for Next.js Frontend (port 3000)..."
FRONTEND_READY=0
i=0
while [ "$i" -lt 60 ]; do
  if ! kill -0 "$FRONTEND_PID" 2>/dev/null; then
    echo ""
    echo "ERROR: Frontend failed to start. Last lines from .riox-logs/frontend.log:"
    tail -n 30 "$LOG_DIR/frontend.log" || true
    pause_and_exit 1
  fi
  if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:3000" >/dev/null 2>&1; then
    FRONTEND_READY=1
    break
  fi
  sleep 0.5
  i=$((i + 1))
done

if [ "$FRONTEND_READY" -eq 1 ]; then
  echo "Frontend ready."
fi

# Open browser on macOS
if command -v open >/dev/null 2>&1; then
  open "http://localhost:3000" >/dev/null 2>&1 || true
fi

# Detect Mac LAN IP & Bonjour hostname
LAN_IP=""
for iface in en0 en1 en2 en3; do
  ip="$(ipconfig getifaddr "$iface" 2>/dev/null || true)"
  if [ -n "$ip" ]; then
    LAN_IP="$ip"
    break
  fi
done
BONJOUR_HOST="$(scutil --get LocalHostName 2>/dev/null || true)"

echo ""
echo "==============================================================="
echo "RioX Terminal is running with FULL PRIVATE LAN access."
echo ""
echo "  Local:    http://localhost:3000"
if [ -n "$LAN_IP" ]; then
  echo "  LAN IP:   http://$LAN_IP:3000"
else
  echo "  LAN IP:   http://<YOUR-MAC-LAN-IP>:3000"
fi
if [ -n "$BONJOUR_HOST" ]; then
  echo "  Bonjour:  http://${BONJOUR_HOST}.local:3000"
fi
echo ""
echo "Logs:"
echo "  Backend:  .riox-logs/backend.log"
echo "  Frontend: .riox-logs/frontend.log"
echo ""
echo "Keep this Terminal window open while using RioX."
echo "If macOS asks 'Allow incoming network connections?', click Allow."
echo "Press Ctrl+C here or double-click STOP_RIOX_TERMINAL.command to stop."
echo "==============================================================="
echo ""

# Wait until either service exits or the user stops RioX
while kill -0 "$BACKEND_PID" 2>/dev/null && kill -0 "$FRONTEND_PID" 2>/dev/null; do
  sleep 1
done

echo ""
echo "One of the RioX services exited. Check .riox-logs/ for details."
cleanup
read -r -p "Press Enter to close this window..." _
