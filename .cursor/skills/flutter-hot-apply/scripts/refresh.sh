#!/usr/bin/env bash
# Apply Flutter web updates after agent edits.
# Usage: refresh.sh reload|restart|relaunch
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$SCRIPT_DIR"
while [[ "$ROOT" != "/" && ! -f "$ROOT/pubspec.yaml" ]]; do
  ROOT="$(dirname "$ROOT")"
done
if [[ ! -f "$ROOT/pubspec.yaml" ]]; then
  echo "could not find pubspec.yaml above $SCRIPT_DIR" >&2
  exit 1
fi
PORT="${FLUTTER_WEB_PORT:-7357}"
MODE="${1:-reload}"
USER_DATA_DIR="${FLUTTER_CHROME_USER_DATA:-/tmp/chrome_dev_egyakin}"

cd "$ROOT"

pid_on_port() {
  lsof -nP -iTCP:"$PORT" -sTCP:LISTEN 2>/dev/null | awk 'NR==2 {print $2}'
}

wait_ready() {
  local i code
  for i in $(seq 1 60); do
    code="$(curl -s -o /dev/null -w '%{http_code}' "http://localhost:${PORT}/" 2>/dev/null || echo 000)"
    if [[ "$code" == "200" ]]; then
      echo "ready http://localhost:${PORT}/ ($MODE)"
      return 0
    fi
    sleep 2
  done
  echo "timeout waiting for http://localhost:${PORT}/" >&2
  return 1
}

stop_app() {
  local pid
  pid="$(pid_on_port || true)"
  if [[ -n "${pid:-}" ]]; then
    kill "$pid" 2>/dev/null || true
    sleep 1
    if kill -0 "$pid" 2>/dev/null; then
      kill -9 "$pid" 2>/dev/null || true
    fi
  fi
  # Orphan flutter tools still bound to the port
  pkill -f "web-port ${PORT}" 2>/dev/null || true
  sleep 1
}

start_app() {
  mkdir -p "$USER_DATA_DIR"
  nohup flutter run -d chrome \
    --web-hostname localhost \
    --web-port "$PORT" \
    --web-browser-flag "--disable-web-security" \
    --web-browser-flag "--user-data-dir=${USER_DATA_DIR}" \
    >"/tmp/egyakin-flutter-${PORT}.log" 2>&1 &
  echo "started flutter run (pid $!) log: /tmp/egyakin-flutter-${PORT}.log"
}

# Flutter web file-watcher usually hot-reloads on save; nudge + verify.
# If the app is down, relaunch.
do_reload() {
  local pid
  pid="$(pid_on_port || true)"
  if [[ -z "${pid:-}" ]]; then
    echo "no app on :$PORT — relaunching"
    start_app
    wait_ready
    return
  fi
  # Touch a dart file's mtime only if watcher is stuck — prefer FS event from
  # the edits already written. Just confirm the server is alive.
  if curl -s -o /dev/null -w '%{http_code}' "http://localhost:${PORT}/" | grep -q 200; then
    echo "reload: app already up on :$PORT (watcher should apply Dart edits)"
    return 0
  fi
  start_app
  wait_ready
}

do_restart() {
  stop_app
  start_app
  wait_ready
}

case "$MODE" in
  reload) do_reload ;;
  restart|relaunch) do_restart ;;
  *)
    echo "usage: $0 reload|restart|relaunch" >&2
    exit 2
    ;;
esac
