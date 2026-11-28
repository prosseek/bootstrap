# _common: 모든 스크립트가 같이 쓰는 함수들

`bootstrap`의 스크립트(`1_first_step`, `2_install_apps`)와 `setup_mac`의 Mac 설정 스크립트는
모두 이 폴더의 `lib.sh`를 읽어서 같은 함수를 쓴다.

```bash
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"
```

경로는 항상 `~/github/prosseek` 아래이므로 상대 경로(`../../../_common/lib.sh`)를 쓰지 않고
절대 경로로 쓴다. 스크립트가 어느 폴더에 있어도, 어디서 실행해도 같은 줄로 읽힌다.

## 왜 파일을 나눴나

`lib.sh` 하나에 모든 것이 들어 있었는데, 성격이 다른 세 가지가 섞여 있었다.

| 성격 | 예 | 어디서 쓰나 |
|---|---|---|
| 모든 OS 공통 | `log`, `run_step`, `finish` | Mac, Linux 모두 |
| 모든 OS 공통 (카테고리 처리) | `run_categories_ext` | brew, mas, apt |
| Mac에서만 동작 | `defaults`, `scutil`, `open`, brew | Mac만 |

문제는 Linux 스크립트도 `lib.sh`를 읽으면 Mac 전용 함수까지 같이 딸려 온다는 것이다.
Linux 전용 함수(예: 머신 종류 판별)를 더 넣으면 파일은 더 커진다.
그래서 성격별로 나누고, `lib.sh`는 필요한 것만 골라 읽는 입구로 남겼다.
**스크립트는 `lib.sh`만 읽으면 되므로 호출하는 쪽은 나누기 전과 똑같다.**

## 파일 한눈에 보기

```
_common/
├── lib.sh          입구: 아래 파일들을 읽는다
├── core.sh         log, warn, run_step, manual, check, finish   (모든 OS)
├── categories.sh   categories_ext, run_categories_ext             (모든 OS)
├── mac.sh          brew, defaults, System Settings 패널 ...      (macOS만)
└── linux.sh        linux_type                                    (Linux만)
```

각 파일은 직접 읽지 않는다. 항상 `lib.sh`를 읽는다. (`core.sh`가 먼저 읽혀야 하는데,
`lib.sh`가 그 순서를 지킨다.)

## lib.sh

다른 파일을 순서대로 읽는 일만 한다.

1. `core.sh`: 먼저 읽는다. 다른 파일이 이 파일의 함수와 배열을 쓰기 때문이다.
2. `categories.sh`
3. `mac.sh`: `uname -s`가 `Darwin`(Mac)일 때만 읽는다.
4. `linux.sh`: `uname -s`가 `Linux`일 때만 읽는다.

## core.sh: 모든 스크립트의 기본 틀

스크립트를 "단계(step)"로 나누고, 단계마다 결과를 보여 주고, 끝에 요약표를 만든다.

| 함수 | 하는 일 |
|---|---|
| `log "글"` | `==> 글`을 출력한다. |
| `warn "글"` | 빨간색으로 stderr에 출력하고 실패 목록(`FAILED`)에 기록한다. |
| `run_step 번호 이름 함수` | 함수를 실행하고 결과를 OK, FAIL, SKIP, No Auto로 정리한다. |
| `manual 번호 이름 안내` | 자동화할 수 없는 단계를 No Auto로 기록하고 안내를 마지막에 모아 보여 준다. |
| `check 번호 이름 명령...` | 명령이 성공하면 ok, 실패하면 FAIL로 기록한다. |
| `finish [글...]` | 요약표를 출력한다. 실패가 있으면 목록을 보여 주고 종료 코드 1로 끝난다. |

`run_step`이 결과를 정하는 규칙:

- 함수가 `warn`을 부르지 않고 0을 돌려주면 OK
- 함수가 2를 돌려주면 SKIP (일부러 건너뜀)
- 함수가 3을 돌려주면 No Auto (손으로 해야 함)
- `warn`을 불렀거나 그 밖의 0이 아닌 값이면 FAIL

한 단계가 실패해도 다음 단계는 계속 실행한다. 그래서 스크립트에 `set -e`를 쓰지 않는다.

### 예제

```bash
#!/usr/bin/env bash
set -u
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"

step_1_hello() {
    log "[1] hello"            # 평소처럼 성공
}

step_2_optional() {
    [ -n "${NAME:-}" ] || return 2   # 값이 없으면 건너뜀 (SKIP)
    log "[2] name: $NAME"
}

step_3_manual() {
    manual 3 "Sign in" "System Settings에서 Apple Account로 로그인"
    return 3                   # 손으로 해야 함 (No Auto)
}

main() {
    run_step 1 "Say hello" step_1_hello
    run_step 2 "Optional name" step_2_optional
    run_step 3 "Sign in" step_3_manual
    finish
}

main "$@"
```

실행하면 단계마다 한 줄씩 나오고, 마지막에 요약표가 나온다. (대략 이런 모양)

```
==> [1] hello
    -> [1] OK      Say hello
    -> [2] SKIP    Optional name
    -> [3] No Auto Sign in

================ Summary ================
  [1   ] OK       Say hello
  [2   ] SKIP     Optional name
  [3   ] No Auto  Sign in
=========================================

[No Auto] Do these by hand (same numbers as readme.md):
  3  Sign in: ...
==> Done: no failures
```

## categories.sh: 목록 파일을 카테고리 단위로 처리

설치할 것을 `essential.brewfile`, `essential.mas`, `essential.apt`처럼 카테고리별 파일로 나눠 두고,
카테고리 하나 또는 전체를 같은 방식으로 돌린다.

| 함수 | 하는 일 |
|---|---|
| `categories_ext 폴더 확장자` | `폴더/*.확장자`에서 카테고리 이름만 한 줄씩 출력한다. (`essential.apt` → `essential`) |
| `run_categories_ext 폴더 확장자 함수 [카테고리]` | 카테고리마다 함수를 `run_step`으로 실행한다. 카테고리를 주지 않으면 전부. |
| `CURRENT` | 지금 처리 중인 카테고리 이름. 함수가 어느 파일을 읽을지 알려 준다. |

`run_step`은 함수에 인자를 넘기지 못하므로, 지금 카테고리는 전역 변수 `CURRENT`로 전달한다.

### 예제: apt 설치 스크립트

```bash
install_category() {
    local file="$DIR/aptfile/$CURRENT.apt"      # CURRENT = essential 이면 aptfile/essential.apt
    # ... 한 줄씩 읽어서 설치 ...
}

# essential 하나만
run_categories_ext "$DIR/aptfile" apt install_category essential

# aptfile/ 안의 *.apt 전부
run_categories_ext "$DIR/aptfile" apt install_category
```

새 카테고리를 추가할 때는 `aptfile/notebook.apt` 같은 파일만 만들면 된다. 스크립트는 바꾸지 않는다.

## mac.sh: macOS에서만 필요한 것

Mac에서만 있는 명령(`defaults`, `scutil`, `open`, brew)을 쓰는 함수들이다.

| 함수 | 하는 일 |
|---|---|
| `require_mac_user` | Mac이 아니거나 root로 실행했으면 안내를 출력하고 종료한다. |
| `set_default 도메인 키 -타입 값` | `defaults write`를 하고 다시 읽어서 값을 비교한다. 다르면 실패. |
| `load_brew` | brew를 이 스크립트의 PATH에 올린다. brew가 없으면 1을 돌려준다. |
| `ensure_brew` | brew가 없으면 설치하고 PATH에 올린다. 이미 있으면 아무것도 안 한다. |
| `computer_name [이름]` | 파일 이름에 쓸 컴퓨터 이름을 만든다. 소문자, 영문 숫자 `-` `_`만 남긴다. |
| `queue_pane 번호 URL`, `add_manual 번호 글`, `open_panes` | System Settings 패널을 여러 개 연달아 열어서 뒤로 가기 버튼으로 차례로 보게 한다. |

### 예제

```bash
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"
require_mac_user                         # Mac이 아니면 여기서 끝난다

step_dock_autohide() {
    set_default com.apple.dock autohide -bool true   # 쓰고, 다시 읽고, 비교한다
}

run_step 1 "Dock autohide" step_dock_autohide
finish
```

```bash
# 설치 결과를 기록하는 파일 이름: installed.<컴퓨터 이름>.txt
echo "installed.$(computer_name).txt"    # 예: installed.m4.txt
```

## linux.sh: Linux에서만 필요한 것

| 함수 | 하는 일 |
|---|---|
| `linux_type` | 호스트 이름으로 머신 종류를 한 단어로 출력한다: `rasp`, `macbuntu`, `macb`, `unknown` |

| 호스트 이름 | 출력 | 머신 |
|---|---|---|
| `rasp...` (예: `rasp5-2`) | `rasp` | Raspberry Pi |
| `macbuntu...` | `macbuntu` | MacBook의 Ubuntu (노트북) |
| `macb...` (macbuntu 제외) | `macb` | Mac의 Ubuntu (서버) |
| 그 밖 | `unknown` | |

`macbuntu`는 `macb`로도 시작하므로, 판별은 `macbuntu`를 먼저 검사한다. 순서를 바꾸면 노트북이 서버로 잡힌다.

### 예제

```bash
case "$(linux_type)" in
    rasp)     echo "Raspberry Pi: 화면 끄기 설정" ;;
    macbuntu) echo "노트북: 덮개를 닫아도 절전하지 않기" ;;
    macb)     echo "서버: ssh와 방화벽 설정" ;;
    *)        echo "unknown machine: $(hostname -s)" >&2 ;;
esac
```

## 새 함수는 어디에 넣나

| 새 함수 | 넣을 파일 |
|---|---|
| 모든 OS에서 쓰는 것 | `core.sh` (카테고리 처리면 `categories.sh`) |
| Mac에서만 쓰는 것 | `mac.sh` |
| Linux에서만 쓰는 것 | `linux.sh` |

두 스크립트 이상이 쓰는 함수만 여기에 둔다. 한 스크립트만 쓰는 함수는 그 스크립트 안에 둔다.
