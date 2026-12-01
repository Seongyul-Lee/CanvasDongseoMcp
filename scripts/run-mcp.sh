#!/usr/bin/env bash
# MCP 서버를 띄운다(.mcp.json이 부른다). 표준 출력은 MCP 통신에 쓰이므로 다른 것을 찍지 않는다.
set -euo pipefail
cd "$(dirname "$0")/.."
# 새 버전이 나왔으면 받아 온다(VERSION과 SHA256SUMS가 바뀐다). 실패해도 지금 있는 버전으로 띄운다
if [ -d .git ]; then
  timeout 15 git pull -q --ff-only 1>&2 2>/dev/null || true
fi
bin="$(bash scripts/fetch-binary.sh)"
exec "$bin"
