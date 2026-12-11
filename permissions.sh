#!/usr/bin/env bash
set -euo pipefail
[[ $(cat /etc/codyssey-lab-id 2>/dev/null) == codyssey-isolated-lab-20261211 ]] || { echo '격리된 미션 컨테이너에서만 실행하세요.'; exit 1; }
[[ $(whoami) == learner ]] || { echo 'learner 일반 계정으로 실행하세요.'; exit 1; }
cd /srv/practice
exec 2>&1
PS4='+ $ '
set -x
whoami
id
id devuser
id guestuser
sudo -u devuser bash -c 'printf "team data\n" > /srv/practice/shared/team.txt; cat /srv/practice/shared/team.txt'
expect_denied() {
  local label=$1
  shift
  set +e
  "$@"
  local result=$?
  set -e
  printf '[expected failure] %s exit=%s\n' "$label" "$result"
  [[ $result -ne 0 ]]
}
expect_denied 'guest shared denied' sudo -u guestuser ls /srv/practice/shared
# 파일 쓰기 권한이 없어도 부모 디렉터리 wx가 있으면 삭제할 수 있다.
mkdir -p deletion
chmod 755 deletion
printf 'sample\n' > deletion/read-only.txt
chmod 444 deletion/read-only.txt
ls -ld deletion
ls -l deletion/read-only.txt
rm -f deletion/read-only.txt
test ! -e deletion/read-only.txt
printf '444 file removed: parent directory allows removal.\n'
printf 'sample\n' > deletion/read-only.txt
chmod 444 deletion/read-only.txt
chmod 555 deletion
expect_denied 'parent write denied' rm -f deletion/read-only.txt
chmod 755 deletion
rm -f deletion/read-only.txt
# 읽기·실행·진입 오류와 각 복구를 별도로 실행한다.
printf 'read permission restored\n' > unreadable.txt
chmod 000 unreadable.txt
expect_denied 'read denied' cat unreadable.txt
chmod 644 unreadable.txt
cat unreadable.txt
printf '#!/usr/bin/env bash\nwhoami\n' > run.sh
chmod 644 run.sh
expect_denied 'execute denied' ./run.sh
chmod 755 run.sh
./run.sh
mkdir -p closed
chmod 600 closed
expect_denied 'directory traversal denied' bash -c 'cd /srv/practice/closed'
chmod 700 closed
bash -c 'cd /srv/practice/closed; pwd'
# root 소유 프로세스의 존재만 만들고 ordinary kill 실패를 확인한 뒤 sudo로 정리한다.
sleep 300 & ordinary_pid=$!
root_pid=$(sudo sh -c 'sleep 300 </dev/null >/dev/null 2>&1 & echo $!')
ps -o user,pid,ppid,comm -p "$ordinary_pid","$root_pid"
expect_denied 'cannot kill root process as learner' kill -TERM "$root_pid"
kill -TERM "$ordinary_pid"
sudo kill -TERM "$root_pid"
ls -ld /srv/practice /srv/practice/shared
stat -c '%a %U:%G %n' /srv/practice/shared run.sh
printf 'PERMISSIONS_CHECKS_PASSED\n'
