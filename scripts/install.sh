#!/usr/bin/env bash
#
# claude-myjargon 스킬을 ~/.claude/skills/ 로 심볼릭 링크한다.
#
# 왜 심볼릭 링크인가:
#   스킬을 이 저장소에서 git 으로 버전 관리하면서도, 모든 프로젝트 세션에서
#   자동으로 로드되게 하려면 ~/.claude/skills/ 아래에 있어야 한다.
#   Claude Code 는 스킬 디렉터리 심볼릭 링크를 공식 지원한다.
#
# 왜 검사와 설치를 나눴는가:
#   두 스킬은 짝이다. jargon-organize 는 jargon 의 references/ 에 있는 규약 문서를
#   읽는다. 하나만 설치되면 규약 없이 vault 를 고치는 위험한 상태가 된다.
#   그래서 먼저 전부 검사하고, 하나라도 막히면 아무것도 건드리지 않는다.
#
# 여러 번 실행해도 안전하다(idempotent).

set -euo pipefail

# pwd -P 로 심볼릭 링크를 푼 물리 경로를 쓴다.
# 그냥 pwd 를 쓰면 사용자가 입력한 대소문자가 그대로 남아(macOS 는 대소문자를
# 구분하지 않으므로 /Users/x/dev 와 /Users/x/Dev 둘 다 통한다) 다음 실행 때
# 문자열 비교가 어긋나고 멀쩡한 링크를 매번 교체하게 된다.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SKILLS_SRC="$REPO_ROOT/skills"
SKILLS_DST="$HOME/.claude/skills"

SKILLS=(jargon jargon-organize)

echo "claude-myjargon 설치"
echo "  원본: $SKILLS_SRC"
echo "  대상: $SKILLS_DST"
echo

mkdir -p "$SKILLS_DST"

# ── 1단계: 검사만 한다. 아무것도 바꾸지 않는다. ──────────────────────────────
blocked=0

for skill in "${SKILLS[@]}"; do
  src="$SKILLS_SRC/$skill"
  dst="$SKILLS_DST/$skill"

  if [[ ! -f "$src/SKILL.md" ]]; then
    echo "  ✗ $skill — 원본에 SKILL.md 가 없다: $src"
    blocked=1
    continue
  fi

  # 심볼릭 링크가 아닌 무언가가 이미 있으면 절대 건드리지 않는다.
  # -d(디렉터리)만 검사하면 같은 이름의 일반 파일을 ln -sfn 이 조용히 지운다.
  # -e 로 "존재하는가"를 물어야 파일·디렉터리 양쪽을 다 막는다.
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    kind="파일"
    [[ -d "$dst" ]] && kind="디렉터리"
    echo "  ✗ $skill — 심볼릭 링크가 아닌 $kind 가 이미 있다: $dst"
    echo "      내용을 확인해 옮기거나 지운 뒤 다시 실행하라. 이 스크립트는 지우지 않는다."
    blocked=1
    continue
  fi

  # 끊긴 링크(-L 이지만 대상이 없음)는 교체해도 잃을 것이 없다.
  if [[ -L "$dst" && ! -e "$dst" ]]; then
    echo "  · $skill — 끊긴 링크를 교체한다"
    continue
  fi

  # -ef 는 두 경로가 같은 파일을 가리키는지 inode 로 비교한다.
  # 문자열 비교와 달리 대소문자·상대경로·중간 심볼릭 링크에 흔들리지 않는다.
  if [[ -L "$dst" ]] && [[ "$dst" -ef "$src" ]]; then
    echo "  = $skill — 이미 올바르게 연결됨"
    continue
  fi

  if [[ -L "$dst" ]]; then
    echo "  · $skill — 다른 곳을 가리키던 링크를 교체한다 ($(readlink "$dst"))"
  else
    echo "  · $skill — 새로 연결한다"
  fi
done

if [[ $blocked -ne 0 ]]; then
  echo
  echo "설치를 중단한다. 위 문제를 해결하기 전에는 아무 스킬도 설치하지 않는다."
  echo "두 스킬은 짝이라 한쪽만 설치되면 규약 문서를 읽지 못한 채 동작하게 된다."
  exit 1
fi

# ── 2단계: 여기까지 왔으면 전부 안전하다. 실제로 링크한다. ──────────────────
echo
for skill in "${SKILLS[@]}"; do
  ln -sfn "$SKILLS_SRC/$skill" "$SKILLS_DST/$skill"
  echo "  ✓ $skill"
done

echo
echo "설치 완료. 새 세션에서 /jargon, /jargon-organize 를 쓸 수 있다."
echo
echo "남은 수동 작업 — ~/.claude/CLAUDE.md 에 아래를 추가하면 다른 프로젝트에서도"
echo "새 용어를 자동으로 감지해 후보로 제안한다:"
cat <<'SNIPPET'

  ## 용어 포착

  작업 중 사용자가 처음 접하는 개념이 나오면 — 사용자가 직접 물어본 것, 내가 따로 풀어
  설명한 것, 코드에 등장한 업무 도메인 용어, 새로 도입한 기술·라이브러리 개념 —
  답변 맨 끝에 한 줄로 `📓 용어 후보: X, Y` 라고만 남겨라.
  설명을 늘리거나 파일을 미리 만들지 마라. 사용자가 저장을 원하면 `jargon` 스킬을 쓴다.

SNIPPET
