# 권한 오류와 복구

강준권 · 미션 4-1. 실제 수행 결과는 evidence/permissions.txt를 확인합니다.

| 현상 | 원인 | 복구와 확인 |
|---|---|---|
| cat unreadable.txt → Permission denied | 파일의 읽기 비트 000 | chmod 644 unreadable.txt 후 cat 성공 |
| ./run.sh → Permission denied | 실행 비트 없는 644 파일 | chmod 755 run.sh 후 learner 출력 |
| cd closed → Permission denied | 디렉터리의 x 없는 600 | chmod 700 closed 후 pwd 성공 |
| 444 파일 삭제 성공 | 파일 내용 쓰기와 부모 항목 삭제는 다른 권한 | 부모를 555로 바꾸면 삭제 거부, 755로 되돌려 실습 항목 삭제 |
| kill root PID → Operation not permitted | root 프로세스의 신호 권한 없음 | sudo kill로 이 실습이 만든 PID만 정리 |

숫자 chmod는 소유자·그룹·기타 순서이고 r=4,w=2,x=1 합계입니다. 복구 명령은 이 컨테이너 /srv/practice에 만든 실습 항목에만 적용합니다. 운영 데이터 권한을 일괄로 풀거나 chmod 777로 해결하지 않습니다.
