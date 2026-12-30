REPO_ROOT=$(dirname $(readlink --canonicalize $0))/../..

# Export desktop environment shell configuration
eval "$($REPO_ROOT/docker/scripts/environment.sh)"

# Require running inside the desktop environment container
if ! test -f /.dockerenv; then
  echo Run $0 inside the $DESKTOP_ENVIRONMENT_CONTAINER_NAME container
  exit 1
fi

TOKEN=${GITHUB_TOKEN:-$DESKTOP_ENVIRONMENT_GITHUB_TOKEN}

# Find forks with Debian package installations in the Dockerfile
REPOS=$(grep --invert-match '^#' $REPO_ROOT/docker/Dockerfile | \
  awk 'BEGIN { RS = "" } /\.deb/' | \
  grep --extended-regexp --only-matching "(api\.)?github\.com/(repos/)?$DESKTOP_ENVIRONMENT_GITHUB_USER/[A-Za-z0-9._-]+" | \
  sed "s|.*$DESKTOP_ENVIRONMENT_GITHUB_USER/||" | \
  sort --unique)

UPDATES=

# Check each fork for a newer Debian release
for REPO in $REPOS; do
  RELEASE=$(curl -fsSL ${TOKEN:+-H} ${TOKEN:+"Authorization: Bearer $TOKEN"} \
    https://api.github.com/repos/$DESKTOP_ENVIRONMENT_GITHUB_USER/$REPO/releases | \
    jq --raw-output '
      [
        .[]
        | select(.draft | not)
        | .tag_name as $tag
        | .assets[]
        | select(.name | test("(amd64|x86_64|all)\\.deb$"; "i"))
        | {tag: $tag, updated_at, url: .browser_download_url}
      ]
      | max_by(.updated_at) // empty
      | "\(.tag) \(.updated_at) \(.url)"
    ')

  test ${RELEASE:+x} || continue

  read -r TAG UPDATED_AT URL <<EOF
$RELEASE
EOF

  RELEASE_EPOCH=$(date --date $UPDATED_AT +%s)
  RELEASE_DATE=$(date --date $UPDATED_AT '+%Y-%m-%d %H:%M')

  # Find the installed Debian package matching the repository
  PACKAGE=$(dpkg-query --show --showformat '${Status}\t${Package}\n' | awk -v repo=$REPO '
    BEGIN { FS = "\t"; gsub(/[-_]/, "", repo); repo = tolower(repo) }
    $1 == "install ok installed" {
      pkg = tolower($2)
      gsub(/[-_]/, "", pkg)
      if (pkg == repo) { print $2; exit }
    }
  ')

  if test ${PACKAGE:+x} && test -f /var/lib/dpkg/info/$PACKAGE.list; then
    INSTALLED_EPOCH=$(stat --format %Y /var/lib/dpkg/info/$PACKAGE.list)
    INSTALLED_VERSION=$(dpkg-query --show --showformat '${Version}' $PACKAGE)
    INSTALLED_DATE=$(date --date @$INSTALLED_EPOCH '+%Y-%m-%d %H:%M')
  else
    INSTALLED_EPOCH=0
    INSTALLED_VERSION=
  fi

  if [ $RELEASE_EPOCH -le $INSTALLED_EPOCH ]; then
    echo "$REPO: up to date ($INSTALLED_VERSION)"
    continue
  fi

  if test ${INSTALLED_VERSION:+x}; then
    echo "$REPO: $INSTALLED_VERSION ($INSTALLED_DATE) -> $TAG ($RELEASE_DATE)"
  else
    echo "$REPO: not installed -> $TAG ($RELEASE_DATE)"
  fi

  UPDATES="$UPDATES$REPO $TAG $URL
"
done

if ! test ${UPDATES:+x}; then
  echo All packages are up to date
  exit 0
fi

# Download and install newer Debian packages
TEMP_DIR=$(mktemp --directory)
trap 'rm -rf $TEMP_DIR' EXIT

printf '%s' "$UPDATES" | while read -r REPO TAG URL; do
  echo Downloading $REPO $TAG...
  aria2c --dir $TEMP_DIR -o $REPO.deb $URL || exit 1
done || exit 1

sudo nala install $TEMP_DIR/*.deb
