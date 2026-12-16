# Linux 계정·권한 실습

강준권 · 본과정 4-1.
기존 Ubuntu나 Windows 계정을 변경하지 않고 별도의 Docker 컨테이너에서 실습합니다. 공식 Ubuntu 24.04 LTS 이미지를 사용하며 원문의 Ubuntu 22.04 또는 이에 준하는 Linux 조건에 맞춰 기본 권한을 확인합니다.

## 과제 목표와 확인 위치

아래는 과제에서 연습하는 내용을 구현과 실행 기록에 연결한 설명입니다. 각 항목 끝에서 평가자에게 보여줄 자료를 바로 열 수 있습니다.

### 1. 사용자별 파일 권한 확인하기

파일의 소유자·그룹·기타 사용자에게 읽기, 쓰기, 실행 권한을 다르게 줄 수 있습니다. 격리된 Linux 환경에서 실제 계정을 바꿔 접근 결과를 확인했습니다.

**평가자에게 보여줄 곳**

같은 파일에 대해 허용된 사용자와 거부된 사용자의 결과를 비교합니다. [권한 실습](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/permissions.sh) · [권한 재검증](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/evidence/permissions-recheck.txt#L30-L43)

### 2. 폴더 권한으로 파일 생성·삭제 설명하기

파일 내용을 고치는 권한과 폴더에서 파일 이름을 추가하거나 없애는 권한은 다릅니다. 폴더에서 쓰기와 지나갈 수 있는 권한이 있으면 읽기 전용 파일도 삭제할 수 있는 사례를 확인했습니다.

**평가자에게 보여줄 곳**

권한을 바꿨을 때 의도한 실패가 발생하고 다시 복구된 기록을 보여줍니다. [실패·복구 사례](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/failure-recovery.md?plain=1#L43-L50) · [추가 복구 사례](https://github.com/damagez7788-cyber/codyssey-main-mission-4-1/blob/main/failure-recovery.md?plain=1#L79-L91)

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
