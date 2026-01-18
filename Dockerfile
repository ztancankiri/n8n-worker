FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Base packages
RUN apt update -y \
    && apt install -y --no-install-recommends \
       openssh-server \
       ca-certificates \
       curl \
       ffmpeg \
    && mkdir -p /var/run/sshd \
    && rm -rf /var/lib/apt/lists/*

# Install yt-dlp standalone binary (ARCH-AWARE)
RUN arch="$(uname -m)" && \
    case "$arch" in \
      x86_64)  YTDLP_BIN="yt-dlp_linux" ;; \
      aarch64) YTDLP_BIN="yt-dlp_linux_aarch64" ;; \
      armv7l)  YTDLP_BIN="yt-dlp_linux_armv7l" ;; \
      *) echo "Unsupported architecture: $arch" && exit 1 ;; \
    esac && \
    curl -L "https://github.com/yt-dlp/yt-dlp/releases/latest/download/${YTDLP_BIN}" \
      -o /usr/local/bin/yt-dlp && \
    chmod +x /usr/local/bin/yt-dlp

# Headless SSH config
RUN sed -i \
    -e 's/#PasswordAuthentication yes/PasswordAuthentication yes/' \
    -e 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' \
    -e 's/#UsePAM yes/UsePAM no/' \
    /etc/ssh/sshd_config && \
    sed -i 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' \
    /etc/pam.d/sshd

# Inline entrypoint
RUN printf '%s\n' \
'#!/bin/sh' \
'set -e' \
'[ -z "$ROOT_PASSWORD" ] && echo "ROOT_PASSWORD not set" && exit 1' \
'echo "root:$ROOT_PASSWORD" | chpasswd' \
'exec "$@"' \
> /entrypoint.sh \
&& chmod +x /entrypoint.sh

EXPOSE 22

ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D", "-e"]
