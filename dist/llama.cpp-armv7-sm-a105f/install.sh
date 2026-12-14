#!/data/data/com.termux/files/usr/bin/bash
# Install the prebuilt llama.cpp ARMv7 bundle into Termux.
# Run:  bash install.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${HOME}/llama.cpp"

if [ "$(dpkg --print-architecture 2>/dev/null || echo unknown)" != "arm" ]; then
  echo "WARNING: this bundle is for 32-bit ARM (armeabi-v7a) Termux only." >&2
  echo "         dpkg --print-architecture reports: $(dpkg --print-architecture 2>/dev/null || echo unknown)" >&2
fi

mkdir -p "${DEST}/bin" "${HOME}/models"

install -m 755 "${SRC}"/bin/llama-* "${DEST}/bin/"
install -m 755 "${SRC}"/bin/llama-chat "${SRC}"/bin/llama-serve "${SRC}"/bin/llama-tune "${DEST}/bin/"
install -m 644 "${SRC}/README.md" "${DEST}/README.md"
[ -f "${SRC}/LICENSE" ] && install -m 644 "${SRC}/LICENSE" "${DEST}/LICENSE"

# Put the bundle on PATH for future shells (only once).
RC="${HOME}/.bashrc"
LINE='export PATH="$HOME/llama.cpp/bin:$PATH"'
touch "${RC}"
grep -qxF "${LINE}" "${RC}" || printf '\n# llama.cpp (SM-A105F build)\n%s\n' "${LINE}" >> "${RC}"

echo
echo "Installed to ${DEST}"
echo "Open a new shell (or run: source ~/.bashrc), then:"
echo "  llama-chat --help"
echo "  llama-cli --version"
echo
echo "Model directory: ${HOME}/models"
echo "Download a tiny smoke-test model with: bash download-test-model.sh"
