#!/bin/bash
# Claude 클라우드 환경의 "설정 스크립트"에 붙여 넣는 내용(docs/claude-cloud.md). 포크와 GitHub 연결이 필요 없다.
# 배포 저장소를 홈 폴더에 받고, 실행 파일을 받아 두고, MCP 서버를 사용자 범위로 등록한다.
set -u
dir="$HOME/CanvasDongseoMcp"
rm -rf "$dir"
if ! git clone --depth 1 https://github.com/Seongyul-Lee/CanvasDongseoMcp "$dir"; then
  echo "저장소를 받지 못했다"
  exit 0
fi
bash "$dir/scripts/fetch-binary.sh" >/dev/null || echo "실행 파일 미리 받기 실패(세션에서 다시 받는다)"
run="$dir/scripts/run-mcp.sh"
if command -v claude >/dev/null 2>&1; then
  claude mcp remove --scope user canvas-dongseo >/dev/null 2>&1 || true
  claude mcp add --scope user canvas-dongseo -- bash "$run" || echo "claude mcp add 실패"
fi
# claude 명령이 없거나 실패했을 때를 대비해 사용자 설정 파일에도 적는다
python3 - "$run" <<'PY' || echo "사용자 설정 파일 쓰기 실패"
import json, os, sys
path = os.path.expanduser("~/.claude.json")
try:
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
except Exception:
    data = {}
data.setdefault("mcpServers", {})["canvas-dongseo"] = {"command": "bash", "args": [sys.argv[1]]}
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
PY
exit 0
