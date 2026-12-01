#!/usr/bin/env bash
# Codex 클라우드 환경의 "설치 스크립트"에 붙여 넣는 내용(docs/codex-cloud.md). 포크가 필요 없다.
# 배포 저장소를 홈 폴더에 받고, 실행 파일을 받아 두고, Codex 사용자 설정에 MCP 서버를 등록한다.
set -euo pipefail
dir="$HOME/CanvasDongseoMcp"
rm -rf "$dir"
git clone --depth 1 https://github.com/Seongyul-Lee/CanvasDongseoMcp "$dir"
bash "$dir/scripts/fetch-binary.sh" >/dev/null

# 사용자 설정(~/.codex/config.toml)에 canvas-dongseo 항목이 없을 때만 덧붙인다
config="${CODEX_HOME:-$HOME/.codex}/config.toml"
mkdir -p "$(dirname "$config")"
touch "$config"
if ! grep -q '^\[mcp_servers\.canvas-dongseo\]' "$config"; then
  cat >> "$config" <<TOML

[mcp_servers.canvas-dongseo]
command = "bash"
args = ["$dir/scripts/run-mcp.sh"]
startup_timeout_sec = 60
env_vars = ["DONGSEO_STUDENT_ID", "DONGSEO_PASSWORD", "DONGSEO_OTP_SECRET", "EVERYTIME_ETSID", "CBT_ID", "CBT_PASSWORD"]
TOML
fi
