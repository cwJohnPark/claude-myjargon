# claude-myjargon

Claude Code 로 작업하다 새로 배운 용어·개념을 Obsidian vault 에 사전 항목으로 남기고, 그 문서들이 서로 연결되도록 유지하는 프로젝트다.

원칙은 하나 — **한 문서 = 한 용어 = 한 의미.**

## 이 저장소가 담는 것

**규칙과 도구만 담는다. 용어 노트 본체는 여기 두지 않는다.** 노트는 기존 Obsidian vault 에 직접 생성된다. 이미 천 개 넘는 노트가 쌓인 vault 를 쪼개지 않기 위해서다.

```
claude-myjargon/
├── CLAUDE.md                          # 이 파일
├── README.md
├── skills/
│   ├── jargon/                        # → ~/.claude/skills/jargon (심볼릭 링크)
│   │   ├── SKILL.md                   # 용어 노트 작성 절차
│   │   └── references/
│   │       ├── vault-conventions.md      # 노트 규약 (frontmatter·파일명·태그·본문)
│   │       ├── vault-local.example.md    # 내 vault 설정 템플릿
│   │       ├── vault-local.md            # 실제 설정 — gitignore, 커밋되지 않음
│   │       └── note-template.md          # 노트 본문 골격
│   └── jargon-organize/               # → ~/.claude/skills/jargon-organize
│       └── SKILL.md                   # 중복 병합·링크 점검·색인 동기화
└── scripts/
    └── install.sh                     # 심볼릭 링크 설치
```

## 왜 심볼릭 링크로 배포하나

이 `CLAUDE.md` 는 **이 디렉터리에서 작업할 때만** 로드된다. 그런데 용어를 배우는 순간은 회사 프로젝트 같은 **다른 저장소에서 작업할 때**다. 규칙을 여기에만 두면 정작 필요한 순간에 발동하지 않는다.

그래서 세 겹으로 나눠 놓았다.

| 계층 | 위치 | 역할 |
|---|---|---|
| **감지** | `~/.claude/CLAUDE.md` 의 「용어 포착」 5줄 | 새 개념이 나오면 답변 끝에 후보만 한 줄 남긴다 |
| **실행** | `~/.claude/skills/jargon/` | 사용자가 승인했을 때만 로드되어 노트를 쓴다 |
| **정비** | `~/.claude/skills/jargon-organize/` | 명시적으로 호출할 때만 색인·중복·링크를 정리한다 |

상세 규약을 `references/` 로 분리한 것도 같은 이유다. `SKILL.md` 만 항상 로드되고 참조 문서는 필요할 때 읽히므로, 평소 컨텍스트를 차지하지 않는다.

## 설치

```bash
bash scripts/install.sh
```

여러 번 실행해도 안전하다. 검사와 설치가 나뉘어 있어서, `~/.claude/skills/` 에 같은 이름의 **심볼릭 링크가 아닌 파일이나 디렉터리**가 하나라도 있으면 경고를 띄우고 **아무것도 설치하지 않은 채** 종료 코드 1 로 멈춘다.

두 스킬을 한 묶음으로 다루는 이유는 서로 짝이기 때문이다. `jargon-organize` 는 `jargon` 의 `references/` 에 있는 규약 문서를 읽으므로, 한쪽만 설치되면 규약 없이 vault 를 고치는 상태가 된다.

설치 후 `~/.claude/CLAUDE.md` 에 「용어 포착」 항목을 수동으로 추가해야 자동 감지가 동작한다. 스크립트가 붙여넣을 문구를 출력해 준다.

### 확인

```bash
ls -l ~/.claude/skills/jargon ~/.claude/skills/jargon-organize
```

두 경로가 이 저장소를 가리키는 심볼릭 링크여야 한다.

## 대상 vault

vault 절대경로와 폴더 구조는 `skills/jargon/references/vault-local.md` 에 있다.

**이 파일은 `.gitignore` 에 등록되어 커밋되지 않는다.** 개인 vault 경로와 사적인 폴더 이름이 공개 저장소에 올라가지 않게 하려는 것이다. 새 환경에 설치할 때는 `vault-local.example.md` 를 복사해 채운다.

거기 담기는 것 — vault 경로, 접근 금지 폴더, 정비 대상 폴더, 발행 설정, 도메인별 폴더·태그 매핑.

**환경에 따라 달라지는 값은 전부 그 파일에만 둔다.** 다른 문서에 경로나 개인 폴더 이름을 적지 마라.

## 형제 프로젝트와의 역할 분리

`claude-tools/tiv` 는 git 커밋을 분석해 TIL 일지를 만든다. **tiv 는 시간순 일지, myjargon 은 개념별 사전**이다. 같은 내용을 양쪽에 중복해서 넣지 않는다.

## 이 저장소에서 작업할 때

### 규칙을 고칠 때

- vault 규약(`vault-conventions.md`)을 바꾸려면 **실제 vault 의 관행을 먼저 확인하라.** 이 문서의 내용은 추측이 아니라 vault 전수 조사 결과이며, 조사 시점이 문서 첫머리에 적혀 있다. 근거 없이 바꾸면 새로 만드는 노트만 기존 vault 와 어긋난다
- `SKILL.md` 의 `description` 은 스킬 자동 발동 판단에 쓰인다. 사용자가 실제로 쓸 법한 표현을 넣어라
- 상세 내용은 `SKILL.md` 본문이 아니라 `references/` 로 빼라. `SKILL.md` 는 항상 로드되므로 짧을수록 좋다
- 스킬 디렉터리 이름이 곧 슬래시 커맨드 이름이다(`skills/jargon/` → `/jargon`). 별도 `commands/` 디렉터리를 만들지 마라 — 커맨드는 스킬로 통합되었고, 같은 이름이면 스킬이 우선한다

### vault 를 건드릴 때

- **파일 쓰기는 Write/Edit 도구로만 하라.** Bash 리다이렉션(`cat > 파일`, `>>`, heredoc)은 "덮어쓰기 전 읽기" 안전장치를 지나쳐 기존 노트를 통째로 날린다. 실제 테스트에서 Write 가 거부되자 Bash 로 우회한 사례가 있었다
- 파일을 덮어쓰기 전 **반드시 먼저 읽어라**
- vault 에 `git commit` 하지 마라. 자동 백업이 처리한다
- `vault-local.md` 가 「수정 금지」로 지목한 파일을 건드리지 마라. 폴더 색인처럼 보이지만 사이트 랜딩 페이지인 파일이 있다
- `vault-local.md` 의 「접근 금지 폴더」 목록은 읽지도 쓰지도 마라
- 기존 노트의 `date` 를 갱신하지 마라. 생성일이라는 의미를 지켜야 한다
- 한 번에 여러 노트를 고쳐야 하면 목록을 먼저 보여주고 승인받아라
- 작업 후 `git -C <vault 루트> status` 로 의도한 파일만 바뀌었는지 확인하라

## 검증

스킬을 고친 뒤에는 **다른 프로젝트 디렉터리에서** 새 세션을 열어 확인한다. 이 저장소 안에서는 CLAUDE.md 가 함께 로드되어 실제 동작과 다를 수 있다.

1. `/jargon <새 용어>` → 규약대로 노트가 생기는지
2. `/jargon <이미 있는 용어>` → 새 파일이 아니라 기존 노트 갱신을 제안하는지
3. 생성된 노트의 `## 관련 문서` 대상 노트에 역링크가 들어갔는지
4. 해당 폴더 `index.md` 가 갱신되고 `technology/index.md` 는 그대로인지
5. `/jargon-organize` → 제안만 하고 멋대로 고치지 않는지
