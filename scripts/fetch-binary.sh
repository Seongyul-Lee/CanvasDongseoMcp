#!/usr/bin/env bash
# 이 저장소의 VERSION에 적힌 릴리스의 실행 파일을 받아 두고, 그 경로를 표준 출력에 한 줄로 찍는다.
# 받은 파일은 저장소의 SHA256SUMS와 대조한다. 안내 문구는 모두 표준 오류로 보낸다.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
version="$(tr -d '[:space:]' < "$root/VERSION")"
case "$(uname -s)" in
  Linux) ;;
  *) echo "canvas-dongseo-mcp: Linux에서만 실행된다(클라우드 환경용)" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) arch=x86_64 ;;
  aarch64 | arm64) arch=aarch64 ;;
  *) echo "canvas-dongseo-mcp: 지원하지 않는 CPU다($(uname -m))" >&2; exit 1 ;;
esac
name="canvas-dongseo-mcp-linux-$arch"
dir="${CDM_BIN_DIR:-$HOME/.cache/canvas-dongseo-mcp/bin}/$version"
bin="$dir/$name"
expected="$(awk -v n="$name" '$2 == n { print $1 }' "$root/SHA256SUMS")"
[ -n "$expected" ] || { echo "canvas-dongseo-mcp: SHA256SUMS에 $name 이 없다" >&2; exit 1; }
sum_of() { sha256sum "$1" | awk '{ print $1 }'; }
if [ ! -x "$bin" ] || [ "$(sum_of "$bin")" != "$expected" ]; then
  mkdir -p "$dir"
  url="https://github.com/Seongyul-Lee/CanvasDongseoMcp/releases/download/$version/$name"
  echo "canvas-dongseo-mcp: $version 실행 파일을 받는다" >&2
  curl -fsSL --retry 3 -o "$bin.part" "$url"
  if [ "$(sum_of "$bin.part")" != "$expected" ]; then
    rm -f "$bin.part"
    echo "canvas-dongseo-mcp: 받은 파일이 SHA256SUMS와 다르다. 실행하지 않는다" >&2
    exit 1
  fi
  chmod +x "$bin.part"
  mv "$bin.part" "$bin"
fi
printf '%s\n' "$bin"
