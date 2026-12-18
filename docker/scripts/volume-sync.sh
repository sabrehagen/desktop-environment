REPO_ROOT=$(dirname $(readlink --canonicalize $0))/../..

# Export desktop environment shell configuration
eval "$($REPO_ROOT/docker/scripts/environment.sh)"

VOLUME_NAME=$1
VOLUME_PATH=$(test ${VOLUME_NAME:+x} && printenv $VOLUME_NAME)

# Require a valid volume name from environment.sh
if ! test ${VOLUME_PATH:+x}; then
  echo Usage: $0 VOLUME_NAME
  exit 1
fi

# Prevent syncing when the volume or path is already mounted
if docker inspect --format '{{range .Mounts}}{{.Name}}{{"\n"}}{{.Destination}}{{"\n"}}{{end}}' $DESKTOP_ENVIRONMENT_CONTAINER_NAME | grep --fixed-strings --line-regexp --quiet --regexp $VOLUME_NAME --regexp $VOLUME_PATH; then
  echo $VOLUME_NAME is already mounted at $VOLUME_PATH
  exit 1
fi

# Ensure the source directory exists with container user ownership
docker exec $DESKTOP_ENVIRONMENT_CONTAINER_NAME mkdir --parents $VOLUME_PATH || exit 1

CONTAINER_MERGED_DIR=$(docker inspect --format '{{.GraphDriver.Data.MergedDir}}' $DESKTOP_ENVIRONMENT_CONTAINER_NAME)

echo Syncing $DESKTOP_ENVIRONMENT_CONTAINER_NAME:$VOLUME_PATH to $VOLUME_NAME...

# Continuously mirror container directory to desktop environment volume
docker run \
  --init \
  --name $DESKTOP_ENVIRONMENT_CONTAINER_NAME-volume-sync-$VOLUME_NAME \
  --rm \
  --volume $CONTAINER_MERGED_DIR$VOLUME_PATH:/source:ro \
  --volume $VOLUME_NAME:/destination \
  alpine:latest \
  sh -c '
    apk add --no-cache --quiet rsync watchexec &&
    exec watchexec \
      --debounce 1s \
      --ignore-nothing \
      --on-busy-update queue \
      --watch /source \
      -- \
      rsync --archive --delete /source/ /destination/
  '
