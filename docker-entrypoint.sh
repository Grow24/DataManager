#!/bin/sh
# Zeabur routes traffic to ${PORT} (usually 8080); n8n defaults to 5678.
if [ -n "$PORT" ]; then
  export N8N_PORT="$PORT"
fi
exec /docker-entrypoint.sh "$@"
