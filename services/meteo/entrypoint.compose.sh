#!/bin/sh
set -eu

db_host="${DB_PORT_3306_TCP_ADDR:-meteo-mysql}"
db_port="${DB_PORT_3306_TCP_PORT:-3306}"

until python3 - "$db_host" "$db_port" <<'PY'
import socket
import sys

host = sys.argv[1]
port = int(sys.argv[2])

sock = socket.socket()
sock.settimeout(1)
try:
    sock.connect((host, port))
except OSError:
    sys.exit(1)
finally:
    sock.close()
PY
do
    sleep 1
done

cd /srv/meteo-collector
python3 collector.py &
collector_pid=$!

cleanup() {
    kill "$collector_pid" 2>/dev/null || true
}

trap cleanup EXIT INT TERM

cd /srv/meteo
exec node server.js
