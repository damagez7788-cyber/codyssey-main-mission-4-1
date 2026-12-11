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
