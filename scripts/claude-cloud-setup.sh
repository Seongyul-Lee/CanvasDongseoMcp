#!/bin/bash
# Claude 클라우드 환경의 "설정 스크립트"에 붙여 넣는 내용(docs/claude-cloud.md). 포크와 GitHub 연결이 필요 없다.
# 배포 저장소를 홈 폴더에 받고, 실행 파일을 받아 두고, MCP 서버를 등록한다(사용자 설정과 시작 폴더의 .mcp.json).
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
# 환경을 만들거나 고친 직후의 첫 세션에서도 도구가 보이게, 세션이 시작하는 폴더에 .mcp.json도 둔다.
# (그 세션의 Claude Code는 이 스크립트보다 먼저 떠 있어서 위에서 고친 사용자 설정을 읽지 못한다.
#  시작 폴더의 .mcp.json은 세션이 붙을 때 읽는다. 2026-12-01 확인)
for d in "$(pwd)" /home/user; do
  f="$d/.mcp.json"
  if [ -d "$d" ] && { [ ! -e "$f" ] || grep -q '"canvas-dongseo"' "$f"; }; then
    printf '{"mcpServers":{"canvas-dongseo":{"command":"bash","args":["%s"]}}}\n' "$run" > "$f" 2>/dev/null || true
  fi
done
exit 0
