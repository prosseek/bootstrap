# 분류

- apt 패키지: `apt/aptfile/essential.apt`가 자동으로 설치한다 (git, curl, vim, fd-find, fzf, zsh, avahi-utils, openssh-server).
- apt가 아닌 것: `prereq/run.sh`가 자동으로 처리한다 (uv, Oh My Zsh, 로그인 셸을 zsh로 변경). 설치되는 것은 아래에서 지웠다.
- 머신별 설정: ssh 서비스 켜기, ufw, 노트북 절전 방지, 백라이트는 모든 머신에 같은 설정을 적용하는 기준과 맞지 않는다. `setup_linux`에서 처리한다.
  - macbuntu 노트북 설정(뚜껑을 닫아도 잠들지 않기, 백라이트 끄기)은 `setup_linux/macbuntu/run.sh`로 옮겼다. 아래에서 지웠다.
  - ssh 서비스와 ufw 규칙은 `setup_linux/linux/ufw/`로 옮겼다. 아래에서 지웠다. (모든 ufw 변경은 이 폴더에 기록한다)

---

(남은 수동 항목 없음)
