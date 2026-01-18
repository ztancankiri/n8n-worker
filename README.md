# n8n-worker

Minimal Ubuntu 22.04 worker image with SSH access and yt-dlp preinstalled.

## Highlights

- 🔐 SSH-ready container with configurable root password
- 🎬 Built-in `yt-dlp` binary (arch-aware install)
- 🧰 Essentials baked in: `curl`, `ffmpeg`, `ca-certificates`
- 🐧 Based on Ubuntu 22.04

## Build

```sh
docker build -t n8n-worker:latest .
```

## Run

Set a root password via `ROOT_PASSWORD` and expose SSH.

```sh
docker run -d \
  --name n8n-worker \
  -e ROOT_PASSWORD="change-me" \
  -p 2222:22 \
  n8n-worker:latest
```

Connect:

```sh
ssh root@localhost -p 2222
```

## What’s inside

- **OS:** Ubuntu 22.04
- **SSH:** OpenSSH server, password auth enabled
- **Media tools:** `ffmpeg`
- **Downloader:** `yt-dlp` (downloaded from official releases)

## Notes

- ⚠️ This image enables root login with password authentication. Use strong passwords and restrict network access.
- The container will fail fast if `ROOT_PASSWORD` is not set.

## Dockerfile

See `Dockerfile` for the full build steps and entrypoint.
