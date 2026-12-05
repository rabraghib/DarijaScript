#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ ${VERCEL_ENV:-} == preview ]]; then
  # Use one toolchain for the interpreter and its JavaScript bootstrap.
  go_version=1.26.11
  go_sha256=9849f4e04ee35303714e34fbc3ac8ab44ea3e448a95aa182f91e3b9b79c710ec
  toolchain_dir=$(mktemp -d)
  trap 'rm -rf -- "$toolchain_dir"' EXIT

  archive="$toolchain_dir/go.tar.gz"
  curl --fail --silent --show-error --location --retry 3 \
    --output "$archive" "https://go.dev/dl/go${go_version}.linux-amd64.tar.gz"
  printf '%s  %s\n' "$go_sha256" "$archive" | sha256sum --check
  tar -xzf "$archive" -C "$toolchain_dir"

  GOOS=js GOARCH=wasm "$toolchain_dir/go/bin/go" -C .. build -buildvcs=false \
    -o website/public/darijascript-bin-web.wasm .
  cp "$toolchain_dir/go/lib/wasm/wasm_exec.js" public/wasm_exec.js
fi

npm run build
