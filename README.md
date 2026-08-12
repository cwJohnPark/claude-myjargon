# claude-myjargon

Claude Code 로 개발하다 보면 매번 새로운 개념을 만난다. 그런데 그 배움은 대화창 안에서만 살아 있다가 세션이 끝나면 사라진다.

이 프로젝트는 **작업 중 배운 용어를 Obsidian vault 로 흘려보내는 경로**를 만든다.

원칙은 하나 — **한 문서 = 한 용어 = 한 의미.**

## 어떻게 동작하나

```mermaid
flowchart TD
    A["다른 프로젝트에서 작업 중"] --> B["새 개념 등장<br/>내가 질문했거나 · Claude 가 설명을 덧붙였거나<br/>코드에 업무 용어가 나왔거나 · 새 기술을 도입했거나"]
    B --> C["Claude 가 답변 끝에 한 줄<br/>📓 용어 후보: 서킷 브레이커, 백압"]
    C --> D{"내가 저장을 원하는가"}
    D -- 아니오 --> E["아무 일도 일어나지 않는다"]
    D -- 예 --> F["jargon 스킬 발동"]
    F --> G["① 중복 점검<br/>이미 있으면 새로 만들지 않고 기존 노트 갱신"]
    G --> H["② 도메인 폴더 결정"]
    H --> I["③ 관련 노트 탐색"]
    I --> J["④ 노트 작성 · 30~60줄 · 다이어그램 1개 이상"]
    J --> K["⑤ 양방향 위키링크"]
    K --> L["⑥ 폴더 색인 갱신"]
    L --> M["Obsidian vault → 자동 백업 → 웹 발행"]
```

**Claude 가 먼저 파일을 만드는 일은 없다.** 후보만 제안하고, 내가 승인해야 쓴다. 승인 게이트가 곧 품질 게이트다.

## 설치

```bash
git clone <이 저장소> ~/dev/claude-tools/claude-myjargon
cd ~/dev/claude-tools/claude-myjargon
bash scripts/install.sh
```

스크립트가 `skills/*` 를 `~/.claude/skills/` 로 심볼릭 링크한다. 이렇게 하면 저장소에서 git 으로 버전 관리하면서도 모든 프로젝트 세션에서 스킬이 로드된다.

마지막으로 `~/.claude/CLAUDE.md` 에 아래를 추가한다. 이게 있어야 다른 프로젝트에서 용어 후보를 자동으로 제안한다.

```markdown
## 용어 포착

작업 중 사용자가 처음 접하는 개념이 나오면 — 사용자가 직접 물어본 것, 내가 따로 풀어
설명한 것, 코드에 등장한 업무 도메인 용어, 새로 도입한 기술·라이브러리 개념 —
답변 맨 끝에 한 줄로 `📓 용어 후보: X, Y` 라고만 남겨라.
설명을 늘리거나 파일을 미리 만들지 마라. 사용자가 저장을 원하면 `jargon` 스킬을 쓴다.
```

## 사용법

| 명령 | 하는 일 |
|---|---|
| `/jargon <용어>` | 용어 노트 한 건을 작성한다 |
| `/jargon-organize duplicates` | 중복·유사 용어를 찾아 병합을 제안한다 |
| `/jargon-organize links` | 존재하지 않는 노트를 가리키는 링크를 찾는다 |
| `/jargon-organize orphans` | 아무도 링크하지 않는 고아 노트를 찾는다 |
| `/jargon-organize index` | 폴더 색인(`index.md`)을 실제 파일 목록과 맞춘다 |
| `/jargon-organize all` | 위 넷을 순서대로 (각 단계마다 승인) |

명시적으로 부르지 않아도, "이거 용어로 남겨줘" 같은 말에 스킬이 알아서 발동한다.

## 노트가 어떻게 생기나

```markdown
---
title: "ESB Enterprise Service Bus"
date: 2026-08-12
tags:
  - technology
  - software-architecture
  - esb
  - integration
aliases:
  - ESB
  - 엔터프라이즈 서비스 버스
publish: true
---
**ESB(Enterprise Service Bus)** 는 서로 다른 시스템 사이의 통신을 중앙 버스가
중개하도록 만든 통합 아키텍처다.

## 왜 필요한가
...

## 핵심 특징
| 구분 | 직접 연결 | ESB |
|---|---|---|
...

## 관련 문서
- [[SOA Service Oriented Architecture]]
- [[MSA Microservice Architecture]]
```

이 형식은 임의로 정한 게 아니라 **vault 에 이미 쌓인 천여 개 노트를 전수 조사해 뽑아낸 실제 관행**이다. `skills/jargon/references/vault-conventions.md` 에 근거와 함께 정리해 두었다.

`aliases` 하나만 새로 도입했다. Obsidian 네이티브 필드라 부작용이 없고, `[[ESB]]` 라고 링크해도 같은 노트로 연결되므로 **표기가 흔들려서 같은 개념의 노트가 두 개 생기는 것을 막는다.**

## 내 vault 에 맞추기

설치 후 한 번만 하면 된다.

```bash
cd skills/jargon/references
cp vault-local.example.md vault-local.md
# 열어서 vault 경로, 접근 금지 폴더, 폴더·태그 매핑을 채운다
```

`vault-local.md` 는 `.gitignore` 에 있어 커밋되지 않는다. **vault 절대경로나 일기 폴더 이름처럼 공개할 이유가 없는 정보는 전부 이 파일에만** 두고, 나머지 문서는 이 파일을 참조한다.

노트는 전용 폴더가 아니라 **기존 도메인 폴더에 편입**된다. `technology/database/` 처럼. 용어집만 따로 격리하면 기존 노트와 링크가 끊기기 때문이다.

## 형제 프로젝트

`claude-tools/tiv` 는 git 커밋을 분석해 TIL 일지를 만든다.

**tiv 는 시간순 일지, myjargon 은 개념별 사전**이다. "어제 뭘 했나"는 tiv, "ESB 가 뭐였지"는 myjargon.
