#!/usr/bin/env bash
# Serve the site and the play export. Safe to run again.
set -euo pipefail

serve() {
  local name="$1"
  local dir="$2"
  local port="$3"

  if [[ ! -d "$dir" ]]; then
    echo "missing ${dir}" >&2
    exit 1
  fi

  if tmux has-session -t "$name" 2>/dev/null; then
    if curl -fsS -o /dev/null "http://127.0.0.1:${port}/"; then
      echo "${name} already ready on ${port}"
      return 0
    fi
    tmux kill-session -t "$name"
  fi

  tmux new-session -d -s "$name" -c "$dir" -- python3 -m http.server "$port" --bind 0.0.0.0
}

serve sable-site /agent/repos/sable 8080
serve sable-play /agent/repos/sable-play 8081

for _ in $(seq 1 50); do
  if curl -fsS -o /dev/null http://127.0.0.1:8080/ \
    && curl -fsS -o /dev/null http://127.0.0.1:8081/; then
    echo "site http://127.0.0.1:8080  play http://127.0.0.1:8081"
    exit 0
  fi
  sleep 0.2
done

echo "static servers did not become ready" >&2
tmux ls || true
exit 1
