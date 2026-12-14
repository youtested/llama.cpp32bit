#!/data/data/com.termux/files/usr/bin/bash
# Quick post-install check. Safe: no model download, no long generation.
set -euo pipefail

BIN="${HOME}/llama.cpp/bin"
MODEL="${HOME}/models/stories15M-q4_0.gguf"

echo "== binaries =="
"${BIN}/llama-cli" --version | head -3
file "${BIN}/llama-cli" 2>/dev/null || true

echo
echo "== cpu backend =="
"${BIN}/llama-cli" --list-devices 2>/dev/null || true

if [ -f "${MODEL}" ]; then
  echo
  echo "== tiny generation test =="
  "${BIN}/llama-cli" -m "${MODEL}" -p "Once upon a time" -n 16 \
    -t 4 -c 256 --no-display-prompt --no-warmup
else
  echo
  echo "No smoke-test model. Run: bash download-test-model.sh"
fi
