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

## 다시 검증한 실제 권한 시험

새 Docker 컨테이너를 네트워크 없이 시작하고 /srv/practice의 실습 자료만 썼습니다. 아래는 [전체 새 실행 기록](evidence/permissions-recheck.txt)에서 간격을 줄여 발췌했습니다. 오류 원문은 그대로 보존했습니다.

### 그룹 설정 → devuser 작성 성공과 guestuser 거부

```text
$ bash -x /opt/codyssey/bootstrap.sh
+ groupadd devteam
uid=1002(devuser) gid=1002(devuser) groups=1002(devuser),1004(devteam)
uid=1003(guestuser) gid=1003(guestuser) groups=1003(guestuser)
+ $ sudo -u devuser bash -c 'printf "team data\n" > /srv/practice/shared/team.txt; cat /srv/practice/shared/team.txt'
team data
+ $ sudo -u guestuser ls /srv/practice/shared
ls: cannot open directory '/srv/practice/shared': Permission denied
```


### 읽기 권한 제거 오류와 복구

```text
+ $ cat unreadable.txt
cat: unreadable.txt: Permission denied
+ $ chmod 644 unreadable.txt
read permission restored
```


### 실행 권한 제거 오류와 복구

```text
+ $ ./run.sh
/opt/codyssey/permissions.sh: line 18: ./run.sh: Permission denied
+ $ chmod 755 run.sh
+ $ ./run.sh
learner
```


### 디렉터리 통과 오류와 복구

```text
+ $ bash -c 'cd /srv/practice/closed'
bash: line 1: cd: /srv/practice/closed: Permission denied
+ $ chmod 700 closed
+ $ bash -c 'cd /srv/practice/closed; pwd'
/srv/practice/closed
```


### 프로세스 계정 확인 → 다른 소유 프로세스 중지 거부

```text
+ $ ps -o user,pid,ppid,comm -p 82,85
USER         PID    PPID COMMAND
learner       82      45 sleep
root          85       1 sleep
/opt/codyssey/permissions.sh: line 18: kill: (85) - Operation not permitted
+ $ sudo kill -TERM 85
```


learner가 자신 소유 프로세스를 종료할 수 있지만 root 프로세스는 소유자나 적절한 권한이 필요합니다. 위 승격은 실습에서 방금 만든 sleep PID의 정리에 한정합니다.

### 파일 권한과 부모 디렉터리 삭제 비교

```text
-r--r--r-- 1 learner learner 7 Dec 11 04:28 deletion/read-only.txt
444 file removed: parent directory allows removal.
+ $ chmod 555 deletion
rm: cannot remove 'deletion/read-only.txt': Permission denied
2770 root:devteam /srv/practice/shared
755 learner:learner run.sh
```


파일 444는 읽기만 가능하지만 이름을 삭제하는 작업은 부모 디렉터리의 w+x 권한에 의존합니다. 부모를 555로 바꾸면 같은 파일도 삭제가 거부됩니다. 파일의 r/w/x는 읽기/수정/실행, 폴더는 목록/항목 변경/통과: 숫자는 r=4, w=2, x=1입니다.
