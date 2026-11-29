# prereq (Linux): setup 전에 필요한 도구와 설정

apt로 설치할 수 없는 도구(uv, Oh My Zsh)를 설치하고, 로그인 셸을 zsh로 바꿉니다.
`setup`(dotfiles)과 `setup_linux`를 실행하려면 이 도구들이 먼저 있어야 해서 이름을 `prereq`(prerequisites)로 지었습니다.

## 순서

```
1_first_step  →  2_install_apps/linux/apt  →  2_install_apps/linux/prereq  →  setup  →  setup_linux
```

apt 단계에서 `zsh`, `git`, `curl`을 설치하므로, 이 단계는 반드시 apt 다음에 실행합니다.
없으면 `install.sh`가 "Run ../apt/run.sh first."라고 알리고 멈춥니다.

## 사용법

```bash
bash run.sh        # sudo 비밀번호를 먼저 받고 install.sh, chsh.sh를 차례로 실행
bash install.sh    # 설치만 (uv, Oh My Zsh)
bash chsh.sh       # 로그인 셸 변경만
```

`chsh`는 설치가 아니라 설정이라서 `install.sh`와 분리했습니다. 한 줄로 apt부터 모두 실행하려면
상위 폴더의 `../runall.sh`를 쓰세요 (apt → prereq 순서).

## 파일 구성

| 파일 | 역할 |
|---|---|
| `run.sh` | `sudo -v`로 비밀번호를 먼저 받고 `install.sh`, `chsh.sh` 실행 |
| `install.sh` | uv, Oh My Zsh 설치 |
| `chsh.sh` | 로그인 셸을 zsh로 변경 |

- 일반 사용자로 실행합니다. root로 실행하면 거부합니다.
- 여러 번 실행해도 안전합니다. 이미 된 단계는 `SKIP`으로 표시합니다.

## 하는 일

| 단계 | 내용 | 확인 방법 (이미 되어 있으면 SKIP) |
|---|---|---|
| `uv` | Python 도구 uv를 `~/.local/bin/uv`에 설치 | `uv` 명령 또는 `~/.local/bin/uv` |
| `ohmyzsh` | Oh My Zsh를 `~/.oh-my-zsh`에 설치 | `~/.oh-my-zsh` 폴더 |
| `chsh` (`chsh.sh`) | 로그인 셸을 zsh로 변경 | `getent passwd`의 셸이 zsh 경로와 같은지 |

## 설치 스크립트를 실행하는 방식

흔히 쓰는 `curl ... | sh`는 다운로드가 실패해도 `sh`가 빈 입력을 "성공"으로 끝내서 실패를 놓칩니다.
그래서 `fetch_and_run`이 임시 파일로 내려받은 뒤 실행합니다.

```bash
curl -fsSL URL -o 임시파일   # 실패하면 여기서 FAIL
sh 임시파일
```

## 옵션을 준 이유

- **uv: `UV_NO_MODIFY_PATH=1`**
  uv 설치 프로그램이 `.profile`/`.bashrc`를 고치지 않게 합니다.
  `~/.local/bin`은 `setup/conf/zsh/zsh/path/path`가 PATH에 넣어 주기 때문입니다.
- **Oh My Zsh: `RUNZSH=no`**
  설치가 끝나도 zsh를 새로 실행하지 않아서 이 스크립트가 계속 진행됩니다.
- **Oh My Zsh: `CHSH=no`**
  셸 변경은 Oh My Zsh 설치 프로그램에 맡기지 않고 `chsh.sh`에서 직접 합니다.
- **Oh My Zsh: `KEEP_ZSHRC=yes`**
  기존 `~/.zshrc`를 `.zshrc.pre-oh-my-zsh`로 바꾸고 새로 만드는 기본 동작을 막습니다.
  `.zshrc`는 다음 단계 `setup`(setup/conf)이 책임집니다.

## 로그인 셸 변경

`chsh.sh`는 `sudo chsh -s $(command -v zsh) $USER`를 사용합니다. `run.sh`가 이미 `sudo -v`를 해 두어서
비밀번호를 다시 묻지 않습니다. 변경은 **다음 로그인부터** 적용되므로 SSH로 접속 중이라면
한 번 로그아웃했다가 다시 접속하세요.

## 설치 확인

```bash
~/.local/bin/uv --version
ls -d ~/.oh-my-zsh
getent passwd $USER | cut -d: -f7     # /usr/bin/zsh 가 나와야 함
```

## 여기에 없는 것

ssh 서비스 켜기, ufw, 노트북 덮개/백라이트 설정은 머신 종류(raspberrypi, macbuntu, macb)마다
다르므로 `../tools_to_install.md`의 수동 항목으로 두고, 나중에 `setup_linux`에서 처리합니다.
