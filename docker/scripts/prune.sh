# Prune stopped containers, dangling images, and unused networks
docker container prune --force
docker image prune --force
docker network prune --force

# Prune buildx caches while preserving the most recent build
for BUILDER in $(docker buildx ls --format json | jq --raw-output 'select(.Nodes | any(.Status == "running")) | .Name'); do
  HISTORY=$(docker buildx history ls --builder $BUILDER --format json | jq --slurp .)

  # Skip builders with an active build
  if echo "$HISTORY" | jq --exit-status 'any(.[]; .status == "Running")' >/dev/null; then
    echo Skipping $BUILDER builder with active build
    continue
  fi

  LATEST_LAYER=$(docker buildx du --builder $BUILDER --format json | jq --raw-output --slurp '
    map(select(.Type == "regular") | .CreatedAt | sub("(\\.[0-9]+)? \\+0000 UTC$"; "Z") | sub(" "; "T")) | max // empty
  ')

  # Find seconds since the most recent build that produced or reused layers
  UNTIL=$(echo "$HISTORY" | jq --arg latest "$LATEST_LAYER" --raw-output '
    first(
      .[] | select(
        .status == "Completed" or
        .cached_steps > 0 or
        ($latest != "" and (.created_at | sub("\\.[0-9]+Z$"; "Z")) <= $latest)
      )
    ) |
    (now | floor) - (.created_at | sub("\\.[0-9]+Z$"; "Z") | fromdateiso8601) + 5
  ')

  echo Pruning $BUILDER builder...
  if test ${UNTIL:+x}; then
    docker buildx prune \
      --builder $BUILDER \
      --filter until=${UNTIL}s \
      --force
  else
    docker buildx prune \
      --builder $BUILDER \
      --force
  fi
done
