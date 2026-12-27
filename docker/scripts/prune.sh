# Prune stopped containers, dangling images, and unused networks
docker container prune --force
docker image prune --force
docker network prune --force

# Prune buildx caches while preserving the most recent build
for BUILDER in $(docker buildx ls --format json | jq --raw-output 'select(.Nodes | any(.Status == "running")) | .Name'); do
  # Preserve the active build's latest committed layer, or the most recent build leaf when idle
  KEEP_ID=$(docker buildx du --builder $BUILDER --format json | jq --raw-output --slurp '
    map(select(.Reclaimable or (.Mutable | not))) as $committed |
    ([$committed[] | (.Parents // [])[]] | unique) as $parents |
    [$committed[] | select(.Type == "regular" and ((.Parents // []) | length > 0))] as $layers |
    [$layers[] | select(.Reclaimable | not)]
    | if length > 0 then
        max_by(.CreatedAt).ID
      else
        [$layers[] | select(.ID as $id | ($parents | index($id)) == null)]
        | max_by(.CreatedAt).ID // empty
      end
  ')

  echo Pruning $BUILDER builder...
  if test ${KEEP_ID:+x}; then
    docker buildx prune \
      --builder $BUILDER \
      --filter id!=$KEEP_ID \
      --force
  else
    docker buildx prune \
      --builder $BUILDER \
      --force
  fi
done
