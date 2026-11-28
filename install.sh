#!/bin/sh
set -eu

cd "$(dirname "$0")"
case "$(uname -sm)" in
  'Darwin arm64') prefix=${PREFIX:-/opt/homebrew} ;;
  'Darwin x86_64') prefix=${PREFIX:-/usr/local} ;;
  *) echo 'This installer requires macOS.' >&2; exit 1 ;;
esac
case "$prefix" in
  /*) ;;
  *) echo 'PREFIX must be absolute.' >&2; exit 1 ;;
esac
if ! "$prefix/bin/node" -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 22 ? 0 : 1)' 2>/dev/null; then
  echo "Install Node.js 22 or later at $prefix/bin/node first (brew install node)." >&2
  exit 1
fi
/usr/bin/shasum -a 256 -c SHA256SUMS
target="$prefix/share/xlmini-task-mcp"
config="$prefix/etc/xlmini-task-mcp.json"
mkdir -p "$target" "$prefix/bin" "$prefix/etc"
# Rename completed files into place so a running client cannot open a partial update.
publish() (
  tmp=$(mktemp "$3.tmp.XXXXXX")
  trap 'rm -f "$tmp"' EXIT
  install -m "$1" "$2" "$tmp"
  mv -f "$tmp" "$3"
)
publish 644 bundle/stdio.mjs "$target/stdio.mjs"
publish 644 LICENSE "$target/LICENSE"
publish 644 THIRD-PARTY-NOTICES.md "$target/THIRD-PARTY-NOTICES.md"
if [ ! -e "$config" ] && [ ! -L "$config" ]; then
  (
    tmp=$(mktemp "$config.tmp.XXXXXX")
    trap 'rm -f "$tmp"' EXIT
    install -m 600 config.example.json "$tmp"
    ln "$tmp" "$config" || [ -f "$config" ]
  )
fi
publish 755 xlmini-task-mcp "$prefix/bin/xlmini-task-mcp"
printf 'Gemini local MCP command: %s\nConfiguration: %s\n' "$prefix/bin/xlmini-task-mcp" "$config"
