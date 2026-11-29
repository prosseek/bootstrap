# 분류

- apt 패키지: `apt/aptfile/essential.apt`가 자동으로 설치한다 (git, curl, vim, fd-find, fzf, zsh, avahi-utils, openssh-server).
- apt가 아닌 것: `prereq/run.sh`가 자동으로 처리한다 (uv, Oh My Zsh, 로그인 셸을 zsh로 변경). 설치되는 것은 아래에서 지웠다.
- 머신별 설정: ssh 서비스 켜기, ufw, 노트북 절전 방지, 백라이트는 모든 머신에 같은 설정을 적용하는 기준과 맞지 않는다. `setup_linux`에서 머신 종류(raspberrypi, macbuntu, macb)별로 처리한다.

---

# SSH
sudo systemctl enable --now ssh

sudo ufw status
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status verbose


## For Notebook (macbuntu) - prevent sleeping

sudo mkdir -p /etc/systemd/logind.conf.d
sudo tee /etc/systemd/logind.conf.d/server-mode.conf <<'EOF'
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
IdleAction=ignore
EOF
sudo systemctl restart systemd-logind

### Light Off
sudo apt install brightnessctl
brightnessctl set 0                                   # 백라이트 끄기
sudo sh -c 'TERM=linux setterm --blank force < /dev/tty1'
