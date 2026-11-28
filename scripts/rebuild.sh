#!/bin/sh
set -eu

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
source_commit=04e4aad2505120250b6c7ce8a059db15e786850c
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$work" init -q
git -C "$work" fetch -q --depth 1 https://github.com/luxiaolei/chatgpt-open-remote-mcp.git "$source_commit"
git -C "$work" checkout -q --detach "$source_commit"
cd "$work"
[ "$(pnpm --version)" = '11.20.0' ] || { echo 'Use pnpm 11.20.0.' >&2; exit 1; }
pnpm install --frozen-lockfile
node_modules/.pnpm/esbuild@0.28.2/node_modules/esbuild/bin/esbuild src/stdio.ts \
  --bundle --platform=node --format=esm --target=node22 --outfile=stdio.mjs \
  '--banner:js=import { createRequire as xlMiniRequire } from "node:module"; const require = xlMiniRequire(import.meta.url);'
cmp stdio.mjs "$repo/bundle/stdio.mjs"
(cd "$repo" && shasum -a 256 -c SHA256SUMS)
