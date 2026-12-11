#!/usr/bin/env bash
# Start the vulnerable server in a container on a private docker network.
# This is the target half of the separate-host test (see evidence/remote-run.log).
#
# Host-specific: passes the NVIDIA device nodes and driver libs into the
# container. Use pocs/run.sh instead if you have a normal host install.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

NETWORK="${NETWORK:-lmdnet}"
NAME="${NAME:-lmdtarget}"
PORT="${PORT:-23334}"
MODEL_DIR="${MODEL_DIR:-$ROOT/.model}"
VENV_SP="${VENV_SP:-${VENV:-/tmp/lmdenv}/lib/python3.12/site-packages}"
LOCAL_SP="${LOCAL_SP:-$HOME/.local/lib/python3.12/site-packages}"
DIST_SP="${DIST_SP:-/usr/lib/python3/dist-packages}"
LIBDIR="/usr/lib/x86_64-linux-gnu"

for f in /dev/nvidia0 /dev/nvidiactl /dev/nvidia-uvm; do
  [ -e "$f" ] || { echo "missing $f (no NVIDIA driver?)"; exit 1; }
done
[ -d "$MODEL_DIR" ] || { echo "missing model dir $MODEL_DIR; run pocs/setup.sh first"; exit 1; }

docker network inspect "$NETWORK" >/dev/null 2>&1 || docker network create "$NETWORK" >/dev/null
docker rm -f "$NAME" >/dev/null 2>&1 || true

docker run -d --name "$NAME" --network "$NETWORK" --shm-size=2g \
  --device /dev/nvidia0 --device /dev/nvidiactl --device /dev/nvidia-uvm \
  --device /dev/nvidia-uvm-tools \
  -v "$VENV_SP":/sp:ro -v "$LOCAL_SP":/sp2:ro -v "$DIST_SP":/sp3:ro \
  -v "$MODEL_DIR":/model:ro \
  -v "$LIBDIR/libcuda.so.1":"$LIBDIR/libcuda.so.1":ro \
  -v "$LIBDIR/libnvidia-ml.so.1":"$LIBDIR/libnvidia-ml.so.1":ro \
  -e PYTHONPATH=/sp:/sp2:/sp3 \
  python:3.12-slim sh -c "apt-get update -qq >/dev/null 2>&1 \
    && apt-get install -y -qq libzmq5 gcc >/dev/null 2>&1 \
    && ln -sf $LIBDIR/libcuda.so.1 $LIBDIR/libcuda.so \
    && PYTHONPATH=/sp:/sp2:/sp3 exec python -c \
       'import sys;from lmdeploy.cli.entrypoint import run;sys.exit(run())' \
       serve api_server /model --backend pytorch --server-name 0.0.0.0 --server-port $PORT" \
  >/dev/null

IP="$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$NAME")"
echo "target container: $NAME ip=$IP network=$NETWORK"
for _ in $(seq 1 60); do
  if docker exec "$NAME" python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:$PORT/health',timeout=2)" 2>/dev/null; then
    echo "healthy: http://$NAME:$PORT  (ip $IP)"
    exit 0
  fi
  sleep 3
done
echo "target did not become healthy; last log lines:"
docker logs "$NAME" 2>&1 | tail -20
exit 1
