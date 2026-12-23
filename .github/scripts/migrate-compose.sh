# Sourced with set -eu after pulling the image. Never tear down the shared project.
legacy_project=${TARGET_DIR##*/}
[ "$COMPOSE_PROJECT_NAME" = "ansanweb-$legacy_project" ] || exit 1
legacy_id=$(docker ps -q --no-trunc \
  --filter "label=com.docker.compose.project=$legacy_project" \
  --filter "label=com.docker.compose.service=ansanweb" \
  --filter "label=com.docker.compose.project.working_dir=$TARGET_DIR")

finish_migration() {
  result=$?
  trap - EXIT
  if [ "$result" -eq 0 ]; then
    docker rm "$legacy_id"
  else
    echo "AnSan deployment failed. Restoring the legacy container."
    docker compose -f docker-compose.yml rm -sf ansanweb || true
    docker start "$legacy_id"
  fi
  exit "$result"
}

if [ -n "$legacy_id" ]; then
  # A quoted ID also prevents stopping multiple containers on an ambiguous match.
  docker stop "$legacy_id"
  trap finish_migration EXIT
fi
