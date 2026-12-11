#!/usr/bin/env bash
set -euo pipefail
[[ $(cat /etc/codyssey-lab-id 2>/dev/null) == codyssey-isolated-lab-20261211 ]] || { echo '격리된 미션 컨테이너에서만 실행하세요.'; exit 1; }
[[ $(id -u) == 0 ]] || { echo '컨테이너 초기 준비만 root로 실행합니다.'; exit 1; }
for u in devuser guestuser; do id "$u" >/dev/null 2>&1 || useradd -m -s /bin/bash "$u"; done
getent group devteam >/dev/null || groupadd devteam
usermod -aG devteam devuser
install -d -o learner -g learner -m 755 /srv/practice
install -d -o root -g devteam -m 2770 /srv/practice/shared
printf 'Bootstrap completed. Run permissions.sh as learner.\n'
