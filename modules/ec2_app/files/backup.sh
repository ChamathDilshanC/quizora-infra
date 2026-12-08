#!/bin/bash
# Streams a compressed database dump to S3. Run nightly by quizora-backup.timer.
# Author: ChamathDilshanC | Created: 2026-12-09 | Last Modified: 2026-12-09
set -euo pipefail

cd /opt/quizora
source ./instance.env

# Nothing to back up before the first deployment.
[ -f app.env ] || exit 0

stamp="$(date -u +%Y%m%dT%H%M%SZ)"
docker compose --env-file app.env exec -T postgres pg_dump -U quizora -d quizora --format=custom |
  aws s3 cp - "s3://$BUCKET/backups/$ENVIRONMENT/quizora-$stamp.dump" --region "$AWS_REGION" --only-show-errors
