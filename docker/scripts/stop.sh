REPO_ROOT=$(dirname $(readlink -f $0))/../..

# Export desktop environment shell configuration
eval "$($REPO_ROOT/docker/scripts/environment.sh)"

# Stop running volume sync containers
docker ps --filter name=^$DESKTOP_ENVIRONMENT_CONTAINER_NAME-volume-sync- --quiet | xargs --no-run-if-empty docker stop

docker rm -f $DESKTOP_ENVIRONMENT_CONTAINER_IMAGE
