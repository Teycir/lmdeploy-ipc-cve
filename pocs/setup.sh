#!/usr/bin/env bash
# Install the exact versions used in the live test and build a tiny local model.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export VENV="${VENV:-$ROOT/.venv}"
export MODEL_DIR="${MODEL_DIR:-$ROOT/.model}"
PY="${PYTHON:-python3}"

command -v "$PY" >/dev/null || { echo "python3 not found"; exit 1; }
"$PY" -m venv "$VENV"
"$VENV/bin/pip" install -q --upgrade pip

echo "[1/5] torch 2.9.0 + cu126 (about 2.5 GB of download, once)"
"$VENV/bin/pip" install -q --index-url https://download.pytorch.org/whl/cu126 'torch==2.9.0'

echo "[2/5] lmdeploy 0.18.0 (--no-deps: optional tilelang stack is not needed)"
"$VENV/bin/pip" install -q --no-deps 'lmdeploy==0.18.0'

echo "[3/5] checkpoint-engine 0.4.2 (the pinned version that calls recv_pyobj)"
"$VENV/bin/pip" install -q 'checkpoint-engine==0.4.2'

echo "[4/5] runtime deps"
"$VENV/bin/pip" install -q fastapi uvicorn pydantic shortuuid mmengine pybase64 \
  'xgrammar>=0.2.0,!=0.2.5.post1' openai 'transformers==5.12.1' safetensors pyzmq requests

echo "[5/5] model files (config + tokenizer only, then random weights)"
mkdir -p "$MODEL_DIR"
for f in config.json tokenizer.json tokenizer_config.json generation_config.json; do
  [ -s "$MODEL_DIR/$f" ] || curl -sfL -o "$MODEL_DIR/$f" \
    "https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct/resolve/main/$f"
done
[ -s "$MODEL_DIR/model.safetensors" ] || "$VENV/bin/python" pocs/build_model.py "$MODEL_DIR"

echo
echo "done. run: pocs/run.sh"
echo "venv:  $VENV"
echo "model: $MODEL_DIR"
