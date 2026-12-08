#!/bin/bash
# Starts the given backend image and rolls back if it does not become healthy.
# Author: ChamathDilshanC | Created: 2026-12-09 | Last Modified: 2026-12-09
# Usage: rollout.sh <image>   (called by deploy.sh)
set -euo pipefail

image="$1"
cd /opt/quizora
source ./instance.env

compose() {
  docker compose --env-file app.env "$@"
}

# Writes app.env for one image. Values are single-quoted so Compose takes them literally.
write_env() {
  umask 077
  {
    aws ssm get-parameters-by-path --region "$AWS_REGION" --path "$PARAMETER_PATH" --with-decryption \
      --query 'Parameters[].[Name,Value]' --output text |
      while IFS=$'\t' read -r name value; do
        printf "%s='%s'\n" "$(basename "$name")" "$value"
      done
    printf "LOG_GROUP='%s'\n" "$LOG_GROUP"
    printf "IMAGE='%s'\n" "$1"
  } > app.env.new
  mv app.env.new app.env
}

healthy() {
  for _ in $(seq 1 60); do
    if [ "$(docker inspect --format '{{.State.Health.Status}}' "$(compose ps -q app)" 2>/dev/null)" = healthy ]; then
      return 0
    fi
    sleep 5
  done
  return 1
}

start() {
  write_env "$1"
  aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "${1%%/*}"
  compose pull --quiet
  compose up -d --remove-orphans
  healthy
}

previous="$(cat current-image 2>/dev/null || true)"

if start "$image"; then
  # The proxy re-reads its configuration in case this rollout changed it.
  compose exec -T caddy caddy reload --config /etc/caddy/Caddyfile || compose restart caddy
  echo "$image" > current-image
  docker image prune --all --force --filter "until=168h" > /dev/null
  echo "deployed $image"
  exit 0
fi

echo "the application did not become healthy" >&2
compose logs --tail 80 app >&2 || true
if [ -n "$previous" ] && [ "$previous" != "$image" ]; then
  echo "rolling back to $previous" >&2
  start "$previous" || echo "rollback failed as well" >&2
fi
exit 1
