#!/data/data/com.termux/files/usr/bin/bash
# Build llama.cpp natively on the Galaxy A10 (SM-A105F) with Termux clang.
# Installs the result into $HOME/llama.cpp/bin.
set -euo pipefail

COMMIT="221f47fe6e5871505825470cbd5ed77cf2100f75"
SRC="${HOME}/src/llama.cpp"
DEST="${HOME}/llama.cpp"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "== device check =="
uname -m
dpkg --print-architecture
if [ "$(uname -m)" != "armv8l" ] && [ "$(uname -m)" != "armv7l" ]; then
  echo "ERROR: expected a 32-bit ARM Termux (uname -m = armv8l)." >&2
  exit 1
fi
if [ "$(dpkg --print-architecture)" != "arm" ]; then
  echo "ERROR: expected dpkg architecture 'arm'." >&2
  exit 1
fi

echo "== tools =="
if ! command -v clang >/dev/null || ! command -v cmake >/dev/null; then
  echo "Install build tools first:"
  echo "  pkg update && pkg install -y clang cmake make git ninja ccache"
  exit 1
fi

command -v termux-wake-lock >/dev/null && termux-wake-lock || true

echo "== source =="
if [ ! -d "${SRC}/.git" ]; then
  mkdir -p "${HOME}/src"
  git init "${SRC}"
  git -C "${SRC}" remote add origin https://github.com/ggml-org/llama.cpp
fi
if ! git -C "${SRC}" cat-file -e "${COMMIT}^{commit}" 2>/dev/null; then
  git -C "${SRC}" fetch --depth 1 origin "${COMMIT}"
fi
git -C "${SRC}" checkout --detach "${COMMIT}"

# clang defines vcvtnq_s32_f32 for AArch32; the upstream fallback collides.
if [ -f "${HERE}/0001-armv7-clang-vcvtnq.patch" ]; then
  git -C "${SRC}" apply --check "${HERE}/0001-armv7-clang-vcvtnq.patch" 2>/dev/null &&
    git -C "${SRC}" apply "${HERE}/0001-armv7-clang-vcvtnq.patch" || true
fi

echo "== configure =="
cmake -S "${SRC}" -B "${SRC}/build" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release \
  -DGGML_NATIVE=OFF \
  -DGGML_CPU_ARM_ARCH=armv8-a \
  -DGGML_LLAMAFILE=OFF \
  -DGGML_OPENMP=OFF \
  -DGGML_CCACHE=ON \
  -DLLAMA_OPENSSL=OFF \
  -DLLAMA_CURL=OFF \
  -DLLAMA_BUILD_TESTS=OFF \
  -DLLAMA_BUILD_UI=OFF \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCMAKE_C_FLAGS="-O3 -march=armv8-a" \
  -DCMAKE_CXX_FLAGS="-O3 -march=armv8-a"

echo "== build (this takes 45-90 min) =="
cmake --build "${SRC}/build" -j2 --target \
  llama-cli llama-server llama-bench llama-quantize

echo "== install =="
mkdir -p "${DEST}/bin"
install -m 755 "${SRC}"/build/bin/llama-* "${DEST}/bin/"

echo
echo "Done. Binaries in ${DEST}/bin"
"${DEST}/bin/llama-cli" --version
