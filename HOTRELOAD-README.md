# Hermes Workspace — Hot Reload Development Setup

## Overview

This setup enables hot reload/auto deploy for the hermes-workspace Docker container. Source code is mounted as a volume so changes are immediately reflected without rebuilding the container.

## Files Created

- `docker-compose.dev.hotreload.yml` — Development overlay for hot reload
- `Dockerfile.dev.hotreload` — Development Dockerfile
- `scripts/start-dev.sh` — Convenience script to start dev environment

## Usage

### Start Hot Reload Development Environment

```bash
./scripts/start-dev.sh
```

Or manually:

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.hotreload.yml up --build
```

### Access the Workspace

Once running, access the workspace at:
- **Main UI**: http://localhost:3000
- **Vite HMR**: http://localhost:3001 (for live reload events)

## How It Works

1. **Volume Mounts**: Source code (`src/`, `public/`, etc.) is mounted into the container
2. **Vite Dev Server**: Runs `pnpm dev` which starts Vite with HMR enabled
3. **HMR Port**: Port 3001 is exposed for Vite's hot module replacement
4. **Auto-Start Agent**: Vite config auto-starts hermes-agent on dev server launch

## Architecture

```
┌─────────────────────────────────────────┐
│  Host Machine (your dev machine)        │
│                                         │
│  ┌───────────────────────────────────┐  │
│  │ docker compose up                │  │
│  │                                  │  │
│  │  hermes-agent (pre-built image)  │  │
│  │  ┌────────────────────────────┐  │  │
│  │  │ Port 8642 (gateway)       │  │  │
│  │  │ Port 9119 (dashboard)     │  │  │
│  │  └────────────────────────────┘  │  │
│  │                                  │  │
│  │  hermes-workspace (dev mode)     │  │
│  │  ┌────────────────────────────┐  │  │
│  │  │ Volume: ./src → /app/src  │  │  │
│  │  │ Volume: ./public → /app/  │  │  │
│  │  │ pnpm dev (Vite HMR)       │  │  │
│  │  │ Port 3000 (UI)            │  │  │
│  │  │ Port 3001 (HMR)           │  │  │
│  │  └────────────────────────────┘  │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

## Stop Development Environment

```bash
docker compose -f docker-compose.yml -f docker-compose.dev.hotreload.yml down
```

## Production vs Development

| Feature | Production (docker-compose.yml) | Development (hot reload) |
|---------|-------------------------------|--------------------------|
| Image | ghcr.io/outsourc-e/hermes-workspace:latest | Built from Dockerfile.dev.hotreload |
| Source | Pre-built dist/ | Live source mounted as volume |
| Server | node server-entry.js | pnpm dev (Vite dev server) |
| HMR | No | Yes (port 3001) |
| Rebuild needed | Yes (docker compose up --build) | No (changes reflected immediately) |

## Troubleshooting

### Port already in use
If port 3000 or 3001 is already in use, Vite will try to find an available port. Check the logs for the actual port used.

### Changes not reflecting
Ensure the volumes are mounted correctly. Check container logs:
```bash
docker logs hermes-workspace
```

### Heres-agent not starting
The Vite dev server auto-starts hermes-agent. If it fails, check that hermes-agent is properly installed or set CLAUDE_AGENT_PATH in .env.
