#!/bin/bash
set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
RUN_DIR="$SCRIPT_DIR/.riox-run"

echo "Stopping RioX Terminal..."

stop_pid() {
  local pid="$1"
  local label="$2"
  if [ -z "$pid" ]; then
    return
  fi
  if kill -0 "$pid" 2>/dev/null; then
    echo "Stopping $label (PID $pid)..."
    pkill -TERM -P "$pid" 2>/dev/null || true
    kill -TERM "$pid" 2>/dev/null || true
    local i=0
    while [ "$i" -lt 10 ] && kill -0 "$pid" 2>/dev/null; do
      sleep 0.2
      i=$((i + 1))
    done
    if kill -0 "$pid" 2>/dev/null; then
      pkill -KILL -P "$pid" 2>/dev/null || true
      kill -KILL "$pid" 2>/dev/null || true
    fi
  fi
}

if [ -f "$RUN_DIR/frontend.pid" ]; then
  stop_pid "$(cat "$RUN_DIR/frontend.pid" 2>/dev/null || true)" "Frontend"
  rm -f "$RUN_DIR/frontend.pid"
fi

if [ -f "$RUN_DIR/backend.pid" ]; then
  stop_pid "$(cat "$RUN_DIR/backend.pid" 2>/dev/null || true)" "Backend"
  rm -f "$RUN_DIR/backend.pid"
fi

# Fallback: stop RioX processes listening on ports 8000 / 3000 if PID files were stale
if command -v lsof >/dev/null 2>&1; then
  for port in 8000 3000; do
    pids="$(lsof -tiTCP:"$port" -sTCP:LISTEN 2>/dev/null || true)"
    for pid in $pids; do
      cmd="$(ps -p "$pid" -o command= 2>/dev/null || true)"
      case "$cmd" in
        *uvicorn*|*app.main:app*|*next*|*"$SCRIPT_DIR"*)
          stop_pid "$pid" "RioX process on port $port"
          ;;
      esac
    done
  done
fi

echo "Done."
sleep 1
