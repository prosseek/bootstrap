# apt 설치 (Linux)

Mac의 `brew/install.sh`에 해당하는 Linux 버전입니다.
`aptfile/*.apt` 파일에 적힌 패키지를 한 줄씩 읽어서 설치합니다.
Raspberry Pi와 Ubuntu(macbuntu, macb) 모두 같은 목록을 씁니다.

## 사용법

```bash
bash run.sh                  # sudo 비밀번호를 먼저 받고 essential 설치 (보통 이것만 실행)
bash install.sh              # 인자 없음 = essential만
bash install.sh essential    # 위와 같음 (명시)
bash install.sh all          # aptfile/*.apt 전부
```

- 일반 사용자로 실행합니다. root로 실행하면 거부합니다. 필요할 때만 `sudo`를 씁니다.
- 여러 번 실행해도 안전합니다. 이미 설치된 패키지는 건너뜁니다.
- bash와 apt만 사용합니다. zsh나 dotfiles가 없는 새 머신에서도 동작합니다.

## 파일 구성

| 파일 | 역할 |
|---|---|
| `run.sh` | 스크립트 폴더로 이동, `sudo -v`로 비밀번호를 미리 받고, `bash install.sh essential` 실행 |
| `install.sh` | 실제 설치 로직 |
| `aptfile/essential.apt` | 설치할 패키지 목록 (한 줄에 패키지 하나) |

## .apt 파일 형식

```
# 주석은 # 뒤에 씁니다
git
fd-find      # 줄 뒤에 주석을 붙여도 됩니다
```

- 한 줄에 패키지 하나. 첫 단어가 패키지 이름입니다.
- `#` 뒤는 주석, 빈 줄은 무시합니다.

## 카테고리 추가

`aptfile/<이름>.apt` 파일만 만들면 됩니다. `install.sh`는 고치지 않습니다.

```bash
# 예: aptfile/dev.apt 를 만든 뒤
bash install.sh dev
bash install.sh all      # essential과 dev 모두
```

## 동작 순서 (install.sh)

1. `apt-get`이 있는지, root가 아닌지 확인 (아니면 중단)
2. `sudo apt-get update`
3. 선택한 카테고리의 `.apt` 파일을 한 줄씩 처리 (`install_category`)
   - `dpkg -s`로 설치 여부를 확인해서 설치되어 있으면 `skip`
   - 아니면 `sudo apt-get install -y` 후 `installed` 또는 `FAIL`
4. `fd` 링크 만들기 (`link_fd`, 아래 참고)
5. `finish`가 성공/실패 요약을 출력

## fd 이름 문제

Debian/Ubuntu/Raspberry Pi OS에서는 `fd-find` 패키지가 `fd`가 아니라 **`fdfind`** 라는 이름으로 설치됩니다.
(`fd`라는 이름은 다른 패키지가 이미 쓰고 있습니다: 전통적인 유닉스 플로피 디스크 포맷 유틸리티`fdutils`의 `fd`) Mac의 brew는 `fd`로 설치합니다.

그래서 `install.sh`의 `link_fd`가 모든 카테고리 설치가 끝난 뒤 링크를 만듭니다.

```
~/.local/bin/fd  ->  /usr/bin/fdfind
```

- `~/.local/bin`은 `setup/conf/zsh/zsh/path/path`에서 PATH 맨 앞에 들어가므로 `fd`가 바로 동작합니다.
- 어떤 카테고리를 설치하든 마지막에 항상 실행됩니다. 다시 실행해도 `ln -sf`라서 안전합니다.
- `fd-find`가 없으면 경고를 내고 실패로 표시합니다.

### 설치 직후 `fd`를 못 찾는 경우

zsh는 셸을 시작할 때 명령어 목록(해시 테이블)을 만듭니다. 링크를 만들기 전에 켜 둔 셸은 새 `fd`를 모릅니다.
`cdf`와 `g`는 못 찾으면 `rehash`를 한 번 하고 다시 찾도록 되어 있어 그대로 동작합니다.
다른 곳에서 `fd`가 안 잡히면 `rehash`를 하거나 `so`로 셸을 새로 시작하세요.

## 출력 예

```
[essential] essential.apt
    skip       git
    skip       curl
    installed  fzf
    -> 1 installed, 7 skipped, 0 failed
    ~/.local/bin/fd -> /usr/bin/fdfind
Done: no failures
```

## apt로 설치하지 않는 것

- uv, Oh My Zsh, 로그인 셸 변경(`chsh`)은 다음 단계인 `../prereq/`가 처리합니다. (`../runall.sh`가 apt → prereq 순서로 실행)
- ssh 서비스 활성화, ufw, 노트북 전용 설정 등은 `../tools_to_install.md`에 수동 항목으로 정리되어 있습니다.
