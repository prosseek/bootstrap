# bootstrap

새 컴퓨터에서 private repo `prosseek/setup`을 clone하는 스크립트.

## 사용법

`git`이 필요하다. bootstrap repo는 public, `setup`은 private이다.

```bash
git clone https://github.com/prosseek/bootstrap.git
cd bootstrap
GH_TOKEN=ghp_xxxxxxxx bash bootstrap.sh
```

`GH_TOKEN`을 생략하면 실행 중에 (입력이 보이지 않게) 물어본다.
`git`이 아직 없는 기기라면 raw 파일로 바로 실행할 수도 있다.

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/prosseek/bootstrap/main/bootstrap.sh)
```

## 토큰

`GH_TOKEN`은 `admin:public_key` 스코프의 GitHub 토큰이다
([만들기](https://github.com/settings/tokens/new?scopes=admin:public_key&description=bootstrap)).

- **이 기기의 SSH 키를 GitHub에 등록할 때 한 번만** 사용한다. 이후 `pull`/`push`는 SSH 키로 하므로 토큰이 기기에 남지 않는다.
- 이 토큰은 읽기 전용이 아니다. 유출되면 공격자가 자기 SSH 키를 계정에 등록해 **모든 repo에 접근**할 수 있다.
  따라서 **끝나면 바로 revoke** 한다 (<https://github.com/settings/tokens>). 만들 때 만료일을 1일로 해 두면 더 안전하다.
- 커밋하지 않는다.
- 쉘 히스토리에 남기기 싫으면 `GH_TOKEN`을 쓰지 말고 프롬프트에 붙여넣는다.
  (Mac의 Bear에서 복사 → SSH로 접속한 서버 터미널에 붙여넣기)

## 동작 순서

1. `ensure_key`: `~/.ssh/id_ed25519_prosseek`가 없으면 만든다.
2. `ensure_github_access`: GitHub가 키를 거부하면 `GH_TOKEN`으로 키를 등록한다.
   이미 접근이 되면 토큰을 묻지 않는다.
3. `clone_setup`: `~/github/prosseek/setup`에 clone (이미 있으면 pull)하고,
   이후 `pull`/`push`가 토큰 없이 되도록 이 키를 repo에 고정한다.

GitHub의 키 제목은 hostname이다. 바꾸려면 `MACHINE_NAME=<name>`을 지정한다.

## 다시 실행하기

여러 번 실행해도 안전하다.

- 키만 새로 만들고 싶으면: `rm ~/.ssh/id_ed25519_prosseek*` 후 다시 실행.
  `~/.ssh` 전체를 지우면 `authorized_keys`(서버 로그인), 다른 계정의 키, `config`도 사라지므로 **절대 지우지 않는다**.
- 이 스크립트는 GitHub의 키를 **삭제하지 않는다**. 포맷한 기기의 옛 키는
  <https://github.com/settings/keys>에서 직접 지운다. (같은 hostname을 쓰는 기기가 여럿이어도 서로의 키를 지우지 않는다.)
- `key is already in use` 오류: 같은 키가 다른 GitHub 계정이나 deploy key로 등록된 경우다.
  그쪽에서 지우거나, 위처럼 키를 새로 만든다.

## 참고: 오래 두는 서버

계정 전체 권한의 SSH 키가 서버에 남는 것이 부담스럽다면, 서버에서는 키를 만든 뒤
`prosseek/setup` repo의 *Settings → Deploy keys*에 **read-only**로 등록하는 방법도 있다.
단, deploy key는 repo마다 따로 등록해야 한다.

## 테스트

사용 중인 기기에서 새 기기 조건을 시험하려면 git 설정을 잠시 치운다.

```bash
mv ~/.config/git ~/.config/git.bak   # 끝나면 복구
```
