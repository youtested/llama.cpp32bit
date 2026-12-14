# llama.cpp for Samsung Galaxy A10 (SM-A105F)

Prebuilt from source for the exact device in `LLAMA_CPP_BUILD_GUIDE_SM-A105F.md`:

- Android `armeabi-v7a` (32-bit ARM only), min API 24, runs on Android 11 / API 30
- `-march=armv8-a` (correct for Cortex-A53/A73 in AArch32 mode, no dotprod/i8mm)
- NEON on, OpenMP off, curl/OpenSSL off, tests off
- static libc++, self-contained binaries (no extra .so to install)
- built with Android NDK r27c clang 18, Release `-O3`, sections stripped

## What is inside

| File | Purpose |
|---|---|
| `bin/llama-cli` | chat / one-shot generation |
| `bin/llama-server` | OpenAI-compatible HTTP server (with web UI) |
| `bin/llama-bench` | measure real tok/s on the phone |
| `bin/llama-quantize` | quantize GGUF models on-device (slow on this SoC) |
| `bin/llama-chat` | tuned wrapper: `-t 4 -c 512`, Qwen chat template |
| `bin/llama-serve` | tuned wrapper for the server |
| `bin/llama-tune` | tries 2/4/6 threads with `llama-bench` |
| `install.sh` | copies everything to `~/llama.cpp`, adds it to PATH |
| `download-test-model.sh` | fetches the 19 MB `stories15M` smoke-test model |
| `build-on-termux.sh` | native rebuild on the phone with Termux clang |

## Install (on the phone)

```sh
# copy the tarball to the phone, then in Termux:
tar xzf llama.cpp-armv7-sm-a105f.tar.gz
cd llama.cpp-armv7-sm-a105f
bash install.sh
source ~/.bashrc

llama-cli --version
```

Get the tiny test model and run it:

```sh
bash download-test-model.sh
llama-cli -m ~/models/stories15M-q4_0.gguf -p "Once upon a time" -n 32 -t 4 -c 512
```

## Use a real model

Put GGUF files in `~/models` (internal storage, not the microSD):

```sh
llama-chat ~/models/qwen2.5-coder-0.5b-instruct-q4_k_m.gguf
llama-serve ~/models/qwen2.5-coder-0.5b-instruct-q4_k_m.gguf
```

`llama-chat` with no argument uses
`~/models/qwen2.5-coder-0.5b-instruct-q4_k_m.gguf`.

One-shot prompt:

```sh
llama-cli -m ~/models/qwen2.5-coder-0.5b-instruct-q4_k_m.gguf \
  -p "Write a Python function that adds two numbers." \
  -n 128 -t 4 -c 512 --no-display-prompt
```

Server test from another Termux session:

```sh
curl -s http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","content":"Say hi."}],"max_tokens":32}'
```

## Resource rules for this phone

- Keep `-t 4` (2 big + 2 little cores). `llama-tune` proves it per boot state.
- Keep `-c 512` for chat; `-c 1024` is the practical maximum.
- Leave mmap enabled. Models on internal storage only.
- 0.5B models work; 1.5B models swap and run at ~0.3-1 tok/s; 3B+ will be killed.
- Q4_0/Q5_0/Q8_0 are fastest on this 32-bit NEON build. K-quants work but fall
  back to scalar kernels for some ops.
- Do not pass `-ngl`: there is no usable GPU backend on this ABI.
- Expect throttling after 10-15 minutes; keep the phone charged.

## Rebuild from source on the phone (optional)

```sh
bash build-on-termux.sh
```

This clones the same pinned commit, applies the one-line clang/ARMv7 fix, builds
with `-j2`, and installs the result over `~/llama.cpp/bin`. It takes 45-90
minutes and needs ~2 GB free. Use `termux-wake-lock` and keep Termux in the
foreground of Android's background policy.

## Why not the official release binaries

They are aarch64 (64-bit) only. This phone has a 32-bit-only userspace
(`armeabi-v7a,armeabi`), so only source builds like this one can run.
