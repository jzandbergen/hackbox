FROM debian:trixie-slim

ARG TARGETARCH
ARG NATS_VERSION=0.5.2
ARG MISE_VERSION=v2026.12.0
ARG FZF_VERSION=v0.75.0
ARG VUNDLE_REF=5548a1a937d4e72606520c7484cd384e6c76b565
ARG PGDG_KEY_FINGERPRINT=B97B0AFCAA1A47F044F244A07FCC7D46ACCC4CF8
ARG PG_CLIENT_VERSION=18

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get -y upgrade && \
    apt-get -y --no-install-recommends install \
        bash-completion \
        ca-certificates \
        curl \
        dnsutils \
        git \
        gnupg \
        iperf \
        iproute2 \
        iputils-ping \
        ncat \
        net-tools \
        nmap \
        pgformatter \
        shelldap \
        socat \
        tcpdump \
        telnet \
        vim \
        wget && \
    rm -rf /var/lib/apt/lists/*

RUN install -d /usr/share/postgresql-common/pgdg && \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
        -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc && \
    gpg --show-keys --with-colons /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
        | grep -q "^fpr:::::::::${PGDG_KEY_FINGERPRINT}:" && \
    . /etc/os-release && \
    echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt ${VERSION_CODENAME}-pgdg main" \
        > /etc/apt/sources.list.d/pgdg.list && \
    apt-get update && \
    apt-get -y --no-install-recommends install postgresql-client-${PG_CLIENT_VERSION} && \
    rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /tmp/nats.deb \
        "https://github.com/nats-io/natscli/releases/download/v${NATS_VERSION}/nats-${NATS_VERSION}-${TARGETARCH}.deb" && \
    dpkg -i /tmp/nats.deb && \
    rm -f /tmp/nats.deb

RUN git clone https://github.com/VundleVim/Vundle.vim.git /root/.vim/bundle/Vundle.vim && \
    git -C /root/.vim/bundle/Vundle.vim checkout "${VUNDLE_REF}" && \
    git clone --depth 1 --branch "${FZF_VERSION}" https://github.com/junegunn/fzf.git /root/.fzf && \
    /root/.fzf/install && \
    curl -fsSL https://mise.run | MISE_VERSION="${MISE_VERSION}" sh

ENV PATH=/root/.local/bin:${PATH}

COPY files/root/.bashrc /root/.bashrc
COPY files/root/.vimrc /root/.vimrc

RUN vim +PluginInstall +qall

WORKDIR /root
