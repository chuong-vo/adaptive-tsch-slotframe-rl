# CPU/Cooja subset of contiki-ng/tools/docker/Dockerfile
FROM ubuntu:22.04@sha256:b000e69a50ff940390233025e7a337fb8469b509e2334fa4d018ac30f3e18cdb
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends build-essential git ca-certificates python3-dev python3-venv openjdk-17-jdk iproute2 procps psmisc util-linux mosquitto mosquitto-clients libpng-dev libxtst6 unzip wget && apt-get clean
RUN useradd -m -u 1000 user
USER user
WORKDIR /home/user
COPY --chown=user:user setup_rl_env.sh requirements-rl.txt ./
COPY --chown=user:user SDWSN-controller SDWSN-controller
COPY --chown=user:user reproduction/requirements-lock.txt ./requirements-lock.txt
RUN PIP_CONSTRAINT=/home/user/requirements-lock.txt bash setup_rl_env.sh .venv-rl cpu
ENV PATH=/home/user/.venv-rl/bin:$PATH CONTIKI_NG=/home/user/contiki-ng PYTHONPATH=/home/user/SDWSN-controller LC_ALL=C.UTF-8
COPY --chown=user:user contiki-ng contiki-ng
COPY --chown=user:user run_trend_sweep.py run_long_run_with_seed.sh ./
COPY --chown=user:user reproduction reproduction
