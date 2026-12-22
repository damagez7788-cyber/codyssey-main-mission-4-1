# Linux 계정·권한 실습

강준권 · 본과정 4-1.
기존 Ubuntu나 Windows 계정을 변경하지 않고 별도의 Docker 컨테이너에서 실습합니다. 공식 Ubuntu 24.04 LTS 이미지를 사용하며 원문의 Ubuntu 22.04 또는 이에 준하는 Linux 조건에 맞춰 기본 권한을 확인합니다.

## 과제 목표와 확인 위치

**계정에 따라 달라지는 파일 권한** · 인용문은 코디세이의 과제 목표 원문입니다.

격리된 Linux 실습 환경에서 같은 파일과 폴더를 여러 계정으로 확인했습니다. 명령을 실행한 계정과 그 계정에 적용된 권한을 함께 읽으면 성공과 거부가 갈린 이유를 알 수 있습니다.

### 1. 계정과 그룹을 만들고 현재 사용자 확인하기

> 사용자와 그룹을 만들고 계정을 전환한 뒤, 지금 명령어를 실행하는 주체를 확인할 수 있다.

**쉽게 이해하기**

같은 컴퓨터라도 개발자와 방문자가 할 수 있는 일은 다릅니다. 계정을 바꾼 다음 이름과 소속 그룹을 확인해야 누구의 권한으로 시험한 결과인지 알 수 있습니다.

**구현 원리**

**계정**은 명령을 실행하는 주체이고 **그룹**은 여러 계정에 같은 권한을 주는 단위입니다. 준비 단계에서 개발자와 방문자 계정을 만들고 개발자만 `devteam`에 추가했습니다. 이후 일반 사용자 `learner`로 전환했습니다.

**예시와 확인 방법**

`whoami`로 현재 사용자가 `learner`인지 확인하고 `id`로 사용자와 소속 그룹을 확인합니다. `id devuser`는 개발자의 정보를 조회하는 명령입니다. 실제로 개발자 권한으로 명령을 실행한 곳은 `sudo -u devuser` 줄입니다.

**관련 소스코드**

- [계정과 그룹 준비 · `bootstrap.sh` 4~8줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/bootstrap.sh#L4-L8)
- [전환과 그룹 확인 · `evidence/permissions-recheck.txt` 14~30줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L14-L30)

### 2. 파일과 폴더에서 읽기·쓰기·실행 권한이 달라지는 이유

> 파일과 디렉토리에서 rwx 세 자리가 각각 무엇을 결정하는지 구분할 수 있다.

**쉽게 이해하기**

폴더는 서류함, 파일은 그 안의 서류라고 생각하면 됩니다. 서류 내용을 고치는 권한과 서류함에서 서류를 꺼내 없애는 권한은 각각 파일과 상위 폴더에서 확인합니다.

**구현 원리**

파일의 `r`은 내용 읽기, `w`는 내용 수정, `x`는 실행입니다. 폴더의 `r`은 안에 있는 이름 목록 보기, `w`는 항목 추가·삭제, `x`는 폴더를 통과해 항목에 접근하기입니다. 이 실습에서 파일을 지우려면 부모 폴더에 쓰기와 통과 권한이 모두 필요했습니다.

**예시와 확인 방법**

같은 읽기 전용 파일(444)을 두 번 비교합니다. 소유자가 부모 폴더에 쓸 수 있을 때는 파일을 지울 수 있었고, 부모 폴더가 555가 되자 삭제가 거절됐습니다. 파일 내용을 쓰는 동작과 폴더에서 이름을 지우는 동작의 차이입니다.

**관련 소스코드**

- [삭제 조건을 바꾼 실험 · `permissions.sh` 25~39줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/permissions.sh#L25-L39)
- [두 삭제 결과 · `evidence/permissions-recheck.txt` 45~69줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L45-L69)

### 3. 공유 폴더에 그룹 구성원만 쓸 수 있게 설정하기

> 공유 디렉토리를 그룹 구성원만 쓰게 설정하고, 그룹에 속하지 않은 계정이 거부되는 것을 확인한 뒤 권한 값의 소유자, 그룹, 기타 세 자리 가운데 어느 자리가 거부를 만드는지 설명할 수 있다.

**쉽게 이해하기**

공유 폴더의 권한을 읽을 때는 먼저 내가 소유자인지, 해당 그룹 구성원인지, 둘 다 아닌지 확인합니다. 이 실습에서 방문자에게 적용되는 마지막 숫자가 0이어서 새 파일을 만들 수 없습니다.

**구현 원리**

`2770`의 마지막 세 자리는 왼쪽부터 소유자 7, 그룹 7, 기타 0입니다. 7은 읽기·쓰기·통과를 모두 허용하고 0은 모두 거부합니다. 맨 앞 2는 새 항목이 폴더의 그룹을 물려받게 하는 설정입니다.

**예시와 확인 방법**

공유 폴더의 소유자는 `root`, 그룹은 `devteam`입니다. 개발자는 그룹의 7이 적용돼 파일을 만들고 읽었습니다. 방문자는 소유자도 그룹원도 아니므로 마지막 **기타 0**이 적용돼 목록 조회부터 거부됐습니다.

**관련 소스코드**

- [소유자와 권한 값 · `evidence/permissions-recheck.txt` 144~149줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L144-L149)
- [개발자 성공과 방문자 거부 · `evidence/permissions-recheck.txt` 26~43줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L26-L43)
- [계정별 검사 · `permissions.sh` 9~24줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/permissions.sh#L9-L24)

### 4. 같은 접근 거부 문구에서 서로 다른 원인 찾기

> 같은 문구의 거부 메시지가 서로 다른 원인에서 나올 수 있다는 것을 이해한다.

**쉽게 이해하기**

‘권한이 없습니다’라는 말만으로는 어디가 막혔는지 알 수 없습니다. 폴더에 들어갈 수 있는지부터 확인한 뒤 파일을 읽거나 쓸 수 있는지 따로 확인합니다.

**구현 원리**

`Permission denied`는 요청한 동작이 허용되지 않았다는 뜻입니다. 어떤 권한이 빠졌는지는 명령과 대상을 함께 봐야 합니다. 파일 읽기 실패는 파일의 읽기 권한, 프로그램 시작 실패는 실행 권한, 폴더 이동 실패는 경로의 통과 권한을 확인합니다.

**예시와 확인 방법**

`cat`, `./run.sh`, `cd`가 실패한 줄을 차례로 찾습니다. 권한을 바꾼 뒤 같은 동작을 다시 실행해 파일 내용, 실행 계정, 이동한 경로가 각각 출력되는지 확인합니다.

**관련 소스코드**

- [거부와 복구 코드 · `permissions.sh` 41~56줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/permissions.sh#L41-L56)
- [같은 오류의 세 가지 원인 · `evidence/permissions-recheck.txt` 73~120줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L73-L120)

### 5. 실행 중인 프로그램의 소유자와 sudo 사용 범위

> 실행 중인 프로세스의 계정 권한을 확인해야 하는 이유와 sudo 를 써야 하는 범위를 설명할 수 있다.

**쉽게 이해하기**

프로그램도 실행한 계정의 권한으로 일합니다. 관리자 권한으로만 시험하면 일반 사용자가 겪는 오류가 가려질 수 있으므로 사용자별로 결과를 비교합니다.

**구현 원리**

실행 중인 프로그램을 **프로세스**라고 합니다. 이름이 같아도 어느 계정으로 실행했는지에 따라 종료 권한이 달라집니다. `sudo`는 지정된 명령을 다른 사용자 권한으로 실행하므로 먼저 대상과 소유자를 확인해야 합니다.

**예시와 확인 방법**

`ps` 결과에서 두 `sleep`의 사용자와 프로세스 번호(PID)를 비교합니다. 일반 사용자는 자신의 실습 프로세스를 종료할 수 있지만 관리자 소유 프로세스에는 거부됐습니다. 관리자 소유의 실습 프로세스는 번호와 소유자를 확인한 뒤 관리자 권한으로 정리했습니다.

**관련 소스코드**

- [프로세스 소유자 검사 · `permissions.sh` 57~63줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/permissions.sh#L57-L63)
- [종료 거부와 정리 · `evidence/permissions-recheck.txt` 121~142줄](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L121-L142)

## 격리 환경 실행

```sh
docker build -t codyssey-main-linux:20261211 .
docker run -d --name codyssey-main-linux-20261211 --cap-add NET_ADMIN --memory 512m --cpus 2 -p 127.0.0.1:20022:20022 -p 127.0.0.1:15034:15034 codyssey-main-linux:20261211
docker exec codyssey-main-linux-20261211 bash /opt/codyssey/bootstrap.sh
docker exec -u learner codyssey-main-linux-20261211 bash /opt/codyssey/permissions.sh
```

`build -t`는 Dockerfile로 도구가 든 이미지를 만들고 이름을 붙입니다. `run -d`는 별도 환경을 백그라운드로 만들며 `--name`은 컨테이너 이름, memory/cpus는 실습 자원 한도, `-p 127.0.0.1:...`는 이 컴퓨터에서만 접속하는 포트 연결입니다. NET_ADMIN은 다음 미션의 컨테이너 내부 방화벽 조정을 위한 권한이며 host 네트워크·privileged·Docker 소켓 마운트를 사용하지 않습니다. 기존 앱 컨테이너를 중지하거나 수정하지 않습니다.

bootstrap은 처음에만 필요한 계정·그룹·폴더를 준비합니다. 네 번째 줄은 learner 일반 계정으로 실습을 수행하고 관리 작업만 sudo를 씁니다. learner의 비밀번호 없는 sudo는 **이 폐쇄된 학습 컨테이너에만** 설정하며 운영 서버 설정 예제로 사용하지 않습니다. 각 스크립트는 /etc/codyssey-lab-id 표시가 맞는 컨테이너에서만 실행됩니다.

`[expected failure] ... exit=숫자`는 의도한 권한 거부를 실제로 확인한 것입니다. 마지막 PERMISSIONS_CHECKS_PASSED가 있어야 검사가 끝난 것입니다. root로 전체 실습을 하면 거부 검사가 무의미하므로 스크립트가 차단합니다. 같은 컨테이너는 4-2·4-3·4-4에서 이어서 사용하며 평가 준비 전에는 삭제하지 않습니다.

## 원리

파일 r=내용 읽기, w=내용 수정, x=직접 실행입니다. 디렉터리 r=이름 목록 읽기, w=항목 추가·삭제, x=경로 통과·하위 항목 접근입니다. 디렉터리에서 r만 있으면 이름은 보일 수 있지만 하위 메타데이터·내용 접근은 제한됩니다. **내용 보기에는 용도에 따라 r과 x가 함께 필요합니다.**

644는 소유자 rw, 그룹·기타 r이고 755는 소유자 rwx, 그룹·기타 rx입니다. 444 파일도 부모 디렉터리에 wx가 있으면 삭제할 수 있습니다. 2770의 앞 2는 setgid로 새 파일이 디렉터리 그룹을 이어받게 합니다. 실제 파일의 권한은 umask 등 영향도 받습니다.

실제 stdout과 계정·권한 점검표는 evidence 및 checklist.md에서 확인합니다. permission denied는 접근 거부이며 스크립트에서는 일부러 발생시킨 뒤 chmod로 복구합니다. 실패 복구 설명은 failure-recovery.md에 정리합니다. 프로세스 소유권도 파일과 별도로 검사합니다.

코디세이 공식 평가 요청은 별도 단계입니다. 질문: 쓰기 금지 파일이 삭제되는 이유는? 폴더의 x는 파일 x와 어떻게 다른가? 같은 그룹이 아니면 무엇이 제한되는가? 일반 사용자가 root 프로세스를 끌 수 없는 이유는?

## 2770을 사용한 운영 근거

팀 공유 디렉터리의 2770은 만들거나 고치는 일이 필요한 팀원에게만 rwx를 주며, 그룹 밖 사용자에게는 목록·접근·삭제 권한을 주지 않습니다. 2777을 쓰면 비팀 계정이 파일 이름을 지우거나 자신의 파일을 올릴 수 있어 업무 기록의 변조 위험이 커집니다. 반대로 팀에 새로 들어온 사람은 devteam 소속 승인 및 새 로그인 세션 전에는 자료를 열지 못해 협업이 지연될 수 있습니다. 사용자가 늘어날 때 파일마다 권한을 수정하는 대신 그룹 가입·회수만 적용할 수 있지만, 여러 팀의 권한이 겹치면 탈퇴 누락이 접근 과잉으로 이어지므로 그룹 소속과 공유 경로를 주기적으로 확인합니다. 예외 권한을 넓힐 때는 다른 업무 자료까지 함께 노출되는지 검토합니다.

644는 공개 읽기가 허용된 일반 파일의 결과 예이며, 비밀 자료에 적용하지 않습니다. 700은 개인 폴더의 통과·추가·삭제를 소유자에게만 허용합니다. 전체 로그와 세 가지 오류의 실제 원문·복구 방식은 [오류와 복구](failure-recovery.md), 명령 선택 이유와 대체 확인은 [권한 체크리스트](checklist.md)에서 확인할 수 있습니다.
