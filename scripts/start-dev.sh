# Hermes Workspace — Hot Reload Development Setup
#
# This setup enables hot reload for the hermes-workspace container.
# Source code is mounted as a volume so changes are immediately reflected.
#
# Usage:
#   ./scripts/start-dev.sh
#
# The workspace will run `pnpm dev` which starts Vite dev server with HMR.
# Access the workspace at http://localhost:3000

# Stop any running containers
docker compose down

# Build and start the dev environment
docker compose -f docker-compose.yml -f docker-compose.dev.hotreload.yml up --build