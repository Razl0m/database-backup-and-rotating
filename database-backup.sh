#!/bin/bash
set -e

backup_dir="/root/"
project_dir="/root/"
amount_daily_backup=3
amount_weakly_backup=3

date=$(date +%Y-%m-%d)
day_of_week=$(date +%u)

cd "$project_dir"

docker compose -f compose.prod.yaml exec postgres pg_dumpall | gzip > "$backup_dir/dump_daily_$date.sql.gz"

ls -1t "$backup_dir"/dump_daily_*.sql.gz | sed -e "1,${amount_daily_backup}d" | xargs -d '\n' -r rm

if [ "$day_of_week" -eq 7 ]; then
  docker compose -f compose.prod.yaml exec postgres pg_dumpall | gzip > "$backup_dir/dump_weekly_$date.sql.gz"

  ls -1t "$backup_dir"/dump_weekly_*.sql.gz | sed -e "1,${amount_weakly_backup}d" | xargs -d '\n' -r rm
fi
