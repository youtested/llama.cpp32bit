#!/data/data/com.termux/files/usr/bin/bash
# Fetch an 19 MB storytelling model for smoke-testing the build.
set -euo pipefail

mkdir -p "${HOME}/models"
OUT="${HOME}/models/stories15M-q4_0.gguf"

if [ -f "$OUT" ]; then
  echo "Already present: $OUT"
  exit 0
fi

curl -L --fail --progress-bar -o "$OUT" \
  https://huggingface.co/ggml-org/models/resolve/main/tinyllamas/stories15M-q4_0.gguf

ls -lh "$OUT"
