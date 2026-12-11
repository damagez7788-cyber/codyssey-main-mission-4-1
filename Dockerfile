FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends sudo procps acl ufw openssh-server cron iproute2 curl ca-certificates python3 && rm -rf /var/lib/apt/lists/*
RUN useradd -m -s /bin/bash learner && echo 'learner ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/codyssey-learner && chmod 440 /etc/sudoers.d/codyssey-learner && printf 'codyssey-isolated-lab-20261211\n' > /etc/codyssey-lab-id
COPY bootstrap.sh permissions.sh /opt/codyssey/
RUN chmod 755 /opt/codyssey/*.sh
CMD ["sleep","infinity"]
