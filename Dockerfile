FROM debian:bookworm-slim

ENV PYTHONIOENCODING=utf-8
ENV DEBIAN_FRONTEND=noninteractive

# Base packages
RUN apt-get update && apt-get install -y \
    locales \
    curl \
    wget \
    nmap \
    dnsutils \
    whois \
    netcat-openbsd \
    iputils-ping \
    python3 \
    python3-pip \
    git \
    jq \
    vim-tiny \
    less \
    ca-certificates \
    build-essential \
    unzip \
    --no-install-recommends && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8

# Install Go manually (Debian's golang is too old for nuclei/subfinder)
RUN ARCH=$(dpkg --print-architecture) && \
    case "$ARCH" in \
      amd64) GOARCH=amd64 ;; \
      arm64) GOARCH=arm64 ;; \
      *) echo "Unsupported arch: $ARCH" && exit 1 ;; \
    esac && \
    curl -OL https://go.dev/dl/go1.22.5.linux-${GOARCH}.tar.gz && \
    tar -C /usr/local -xzf go1.22.5.linux-${GOARCH}.tar.gz && \
    rm go1.22.5.linux-${GOARCH}.tar.gz

ENV GOPATH=/root/go
ENV GO111MODULE=on
ENV PATH=$PATH:/usr/local/go/bin:/root/go/bin

# Go-based recon tools
RUN go install -v github.com/ffuf/ffuf/v2@latest && \
    go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest && \
    go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest && \
    go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest && \
    go install -v github.com/projectdiscovery/dnsx/cmd/dnsx@latest && \
    go install -v github.com/projectdiscovery/katana/cmd/katana@latest && \
    go install -v github.com/tomnomnom/assetfinder@latest && \
    go install -v github.com/tomnomnom/waybackurls@latest && \
    go install -v github.com/tomnomnom/anew@latest && \
    go install -v github.com/OJ/gobuster/v3@latest

# Update nuclei templates
RUN nuclei -update-templates -silent || true

# SecLists wordlists
ENV SECLISTS_DIR=/opt/SecLists
RUN git clone --depth 1 https://github.com/danielmiessler/SecLists.git ${SECLISTS_DIR}

RUN ln -s /usr/bin/python3 /usr/bin/python

WORKDIR /scripts

# Python deps
COPY requirements.txt .
RUN pip3 install --break-system-packages --no-cache-dir -r requirements.txt
