# Linux - First Step

Raspberry Pi, macbuntu(노트북), macb(서버)에서 가장 먼저 하는 일이다.
`1_first_step/mac`과 같은 구조이고, 단계 번호는 스크립트가 출력하는 번호(`[1] OK ...`)와 같다.

```
bash 1_hostname.sh   # 호스트 이름 정하기 (sudo 필요)
```

## 1_hostname.sh

`sudo`로 실행하지 말고 본인 계정으로 실행한다. 이름을 입력했을 때만 비밀번호를 묻는다.

호스트 이름이 머신 종류를 정한다. `_common/linux.sh`의 `linux_type`이 이름으로 종류를 판별하기 때문이다.

| 호스트 이름 | `linux_type` | 머신 |
|---|---|---|
| `rasp...` (예: `rasp5-2`) | `rasp` | Raspberry Pi |
| `macbuntu...` | `macbuntu` | MacBook의 Ubuntu (노트북) |
| `macb...` (macbuntu 제외) | `macb` | Mac의 Ubuntu (서버) |
| 그 밖 | `unknown` | 이름을 다시 정한다 |

### 단계

1. 호스트 이름 정하기 (스크립트가 이름을 묻는다. Enter를 누르면 건너뛴다)
    1. 이름은 영문자, 숫자, `-`만 쓴다. `-`로 시작하거나 끝나면 안 된다.
    2. `hostnamectl set-hostname`으로 `/etc/hostname`과 실행 중인 이름을 바꾼다.
    3. `/etc/hosts`의 `127.0.1.1` 줄도 새 이름으로 맞춘다. 맞추지 않으면 `sudo`가 `unable to resolve host`를 출력한다.
    4. `avahi-daemon`이 켜져 있으면 다시 시작한다. `이름.local`로 찾을 수 있게 하기 위해서다.
2. `linux_type`이 `unknown`이 아닌지 확인한다. `unknown`이면 FAIL이고, 이름을 바꿔 다시 실행한다.

손으로 하려면:

```
NAME="rasp5-2"
sudo hostnamectl set-hostname "$NAME"
sudo sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t$NAME/" /etc/hosts
hostnamectl --static
```

### 스크립트가 실행되는 흐름

```
1. Linux이 아니거나 root로 실행했으면 바로 종료
2. ask_hostname   이름을 묻는다. Enter면 빈 값, 규칙에 맞지 않으면 안내하고 빈 값
3. 이름이 있을 때만 sudo -v   비밀번호를 한 번만 묻는다 (이름이 없으면 묻지 않는다)
4. [1] step_1_hostname   이름이 비어 있으면 SKIP, 있으면 설정하고 다시 읽어서 비교
5. [2] step_2_type       linux_type이 unknown이면 FAIL
6. finish           요약표를 출력한다. 실패가 있으면 종료 코드 1
```

질문을 먼저 모두 하고 설정은 나중에 하는 이유는, 질문이 끝난 뒤에는 사람이 지켜보지 않아도 끝까지 실행되게 하기 위해서다.
두 번째 단계는 이름을 건너뛴 경우에도 실행되므로, 이미 이름이 맞는 머신에서 다시 실행해 확인용으로도 쓸 수 있다.

### Mac의 `1_hostname.sh`와 다른 점

두 스크립트는 묻고, `sudo`를 한 번만 묻고, 설정하고, 다시 읽어 비교하는 틀이 같다. 내용은 다르기 때문에 공통 파일로 빼지 않고 각자 두었다.

| | Mac | Linux |
|---|---|---|
| 현재 이름 | `scutil --get ComputerName` | `hostname -s` |
| 이름 검사 | 없음 | 영문자, 숫자, `-`만 (정규식) |
| 설정 | `scutil --set` 3개 (ComputerName, LocalHostName, HostName) | `hostnamectl set-hostname` + `/etc/hosts` + avahi 다시 시작 |
| 확인 | 3개 값을 읽어 비교 | `hostnamectl --static`을 읽어 비교 |
| 추가 단계 | 없음 | 단계 2: `linux_type` 확인 |

Linux에만 단계 2가 있는 이유는 이름이 그대로 머신 종류(rasp, macbuntu, macb)가 되기 때문이다.
세 번째 스크립트(예: Windows)가 생겨 같은 질문 코드가 또 필요해지면 그때 `_common/core.sh`로 옮긴다.

### 알아 둘 점

- 새로 설치한 Ubuntu의 기본 이름은 `ubuntu`라서 `unknown`이 나온다. 그래서 이 스크립트를 가장 먼저 실행한다.
- 일부 Ubuntu 이미지(cloud-init을 쓰는 것)는 재부팅할 때 호스트 이름을 되돌릴 수 있다. 이름이 돌아가면 `/etc/cloud/cloud.cfg`에 `preserve_hostname: true`를 넣는다.

## Linux에서의 전체 순서

```
1_first_step/linux/1_hostname.sh   # 호스트 이름
2_install_apps/linux/apt/run.sh    # apt 패키지 (essential.apt)
setup/conf                         # 설정 파일 (zsh, git ...)
setup_linux                        # 머신 종류별 설정 (rasp, macbuntu, macb)
```
