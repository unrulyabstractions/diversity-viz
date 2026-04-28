#!/bin/bash
# Launch the Diversity-Viz interactive webapp.
#
# Reads ANTHROPIC_API_KEY / OPENAI_API_KEY from the environment if set;
# you can also paste keys into the in-app Settings panel (gear icon).
#
# Usage:
#   ./run.sh                # default port 8001
#   PORT=8080 ./run.sh      # custom port

set -euo pipefail

cd "$(dirname "$0")"

PORT="${PORT:-8001}"

# Open the default browser after the server starts (best-effort, non-fatal).
URL="http://localhost:${PORT}"
(
    sleep 2
    if command -v open >/dev/null 2>&1; then
        open "$URL" || true
    elif command -v xdg-open >/dev/null 2>&1; then
        xdg-open "$URL" || true
    fi
) &

uv run uvicorn diversity_viz.web_server:app --port "$PORT" --reload
