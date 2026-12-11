# 계정·권한·프로세스 점검표

강준권 · Docker 전용 실습 컨테이너. 실제 원문은 evidence/permissions.txt입니다. OS 출력 시각은 컨테이너의 시간대 기준이며 문서 확인일은 한국시간 2026-12-11입니다.

| 항목 | 확인 명령 | 실제 결과 |
|---|---|---|
| 일반 계정 실행 | whoami, id | learner 확인 |
| 역할과 그룹 | id devuser, id guestuser | devuser에 devteam, guestuser에는 없음 |
| 그룹 읽기·쓰기 | sudo -u devuser bash ... | team data 쓰기·읽기 성공 |
| 비그룹 거부 | sudo -u guestuser ls shared | Permission denied·비정상 코드 |
| 444 파일 삭제 | chmod 444 후 rm | 부모 wx가 있어 성공 |
| 부모 쓰기 금지 | chmod 555 deletion 후 rm | Permission denied, 755로 복구 |
| 읽기 복구 | chmod 000→cat, 644→cat | 거부 후 읽기 성공 |
| 실행 복구 | chmod 644→./run.sh, 755→실행 | 거부 후 learner 출력 |
| 진입 복구 | chmod 600→cd, 700→cd | 거부 후 pwd 성공 |
| 프로세스 소유권 | ps, 일반 kill root PID | 소유자 다름·Operation not permitted |
| 실습 PID 정리 | 일반 kill own PID, sudo kill root PID | 이번에 만든 sleep만 종료 |
| 최종 결과 | 스크립트 종료·표시 | exit 0·PERMISSIONS_CHECKS_PASSED |

rwx 의미와 chmod 숫자는 README 및 failure-recovery.md에서 설명합니다. 이 표는 실제 로그를 요약한 것이며 root 계정으로 권한 거부를 흉내 낸 결과가 아닙니다.

## 명령을 고른 이유와 실제 로그 위치

| 확인 | 실제 출력 | 대체 확인 | 이유 |
| --- | --- | --- | --- |
| id devuser | [로그 9행](evidence/permissions-recheck.txt#L9) | getent group devteam | 유효 그룹과 이름·번호 확인 |
| devuser 쓰기 | [로그 30행](evidence/permissions-recheck.txt#L30) | runuser -u devuser -- 명령 | root 실행 성공과 일반 작업의 성공 구분 |
| guestuser 거부 | [로그 39행](evidence/permissions-recheck.txt#L39) | namei -l /srv/practice/shared | 경로 구성 요소 중 차단 위치 찾기 |
| chmod 644, cat | [로그 80행](evidence/permissions-recheck.txt#L80) | stat -c %a unreadable.txt | 복구 전후 읽기 비트 확인 |
| ps 소유자 | [로그 126행](evidence/permissions-recheck.txt#L126) | ps -ef | 실행 주체 비교 |
| stat 파일 모드 | [로그 148행](evidence/permissions-recheck.txt#L148) | ls -ld /srv/practice/shared | 숫자와 소유 그룹 확인 |
| 중지 거부 | [로그 135행](evidence/permissions-recheck.txt#L135) | ps -o user,pid -p PID | 승격 전 대상의 소유·PID 비교 |

소유자/그룹/기타에서 r=4, w=2, x=1입니다. 2770은 setgid 및 소유자·그룹 rwx, 기타 없음이며, 실제 stat 출력은 2770 root:devteam /srv/practice/shared와 755 learner:learner run.sh입니다. ps의 USER 열에서 learner와 root를 판별합니다.

권한 과잉 점검은 실습 경로에서 find /srv/practice -xdev -type f -perm -0002 -print로 기타 사용자 쓰기가 켜진 파일을 찾고, stat 또는 ls -l로 소유자와 의도한 그룹을 확인합니다. 활동 중인 서비스 로그나 업무 파일을 연습용 sudo로 변경·삭제하지 않고, 실제 권한 변경은 해당 업무 관리자의 승인을 따릅니다.
