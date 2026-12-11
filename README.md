# Linux 계정·권한 실습

강준권 · 본과정 4-1 · 작성·실행 지원: 루미짱(Codex).
기존 Ubuntu나 Windows 계정을 변경하지 않고 별도의 Docker 컨테이너에서 실습합니다. 공식 Ubuntu 24.04 LTS 이미지를 사용하며 원문의 Ubuntu 22.04 또는 이에 준하는 Linux 조건에 맞춰 기본 권한을 확인합니다.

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
