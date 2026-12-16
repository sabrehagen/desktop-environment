#!/bin/bash
# Parse BuildKit plain progress output and the Dockerfile into a per-step timing table

BUILD_LOG=$1
DOCKERFILE=$2

test -f $BUILD_LOG && test -f $DOCKERFILE || exit 0

# Collect the preceding comment for each RUN instruction in Dockerfile order
declare -A COMMENT_BY_INDEX
RUN_INDEX=0
PREV_COMMENT=
IN_RUN=false
while IFS= read -r line; do
  if $IN_RUN; then
    if [[ $line =~ \\$ ]]; then
      continue
    fi
    IN_RUN=false
  elif [[ $line =~ ^#\  ]]; then
    PREV_COMMENT=$line
  elif [[ $line =~ ^RUN\  ]]; then
    RUN_INDEX=$((RUN_INDEX + 1))
    if test ${PREV_COMMENT:+x}; then
      COMMENT_BY_INDEX[$RUN_INDEX]=${PREV_COMMENT#\# }
    fi
    PREV_COMMENT=
    if [[ $line =~ \\$ ]]; then
      IN_RUN=true
      continue
    fi
  else
    [[ -z $line || $line =~ ^ARG\  ]] || PREV_COMMENT=
  fi
done < $DOCKERFILE

# Parse BuildKit plain progress output for RUN steps, export steps, and durations
declare -A STEP_STAGE_INDEX
declare -A STEP_CMD
declare -A EXPORT_LABEL
declare -A STEP_TIME

while IFS= read -r line; do
  if [[ $line =~ ^'#'([0-9]+)[[:space:]]+\[stage-0[[:space:]]+([0-9]+)/[0-9]+\][[:space:]]+RUN[[:space:]]+(.*) ]]; then
    STEP_ID=${BASH_REMATCH[1]}
    STEP_STAGE_INDEX[$STEP_ID]=${BASH_REMATCH[2]}
    STEP_CMD[$STEP_ID]=${BASH_REMATCH[3]:0:60}
  elif [[ $line =~ ^'#'([0-9]+)' '(exporting\ to\ image|exporting\ cache.*)$ ]]; then
    STEP_ID=${BASH_REMATCH[1]}
    EXPORT_LABEL[$STEP_ID]=${BASH_REMATCH[2]}
  elif [[ $line =~ ^'#'([0-9]+)' DONE '([0-9.]+)'s' ]]; then
    STEP_ID=${BASH_REMATCH[1]}
    STEP_TIME[$STEP_ID]=${BASH_REMATCH[2]}
  elif [[ $line =~ ^'#'([0-9]+)' CACHED' ]]; then
    STEP_ID=${BASH_REMATCH[1]}
    STEP_TIME[$STEP_ID]=cached
  fi
done < $BUILD_LOG

# Emit RUN steps in Dockerfile order so each pairs with its Dockerfile comment
RUN_NUM=0
while read -r _ STEP_ID; do
  RUN_NUM=$((RUN_NUM + 1))
  DURATION=${STEP_TIME[$STEP_ID]:-unknown}
  LABEL=${COMMENT_BY_INDEX[$RUN_NUM]:-${STEP_CMD[$STEP_ID]}}
  printf '%s\t%s\n' "$LABEL" "$DURATION"
done < <(
  for STEP_ID in "${!STEP_STAGE_INDEX[@]}"; do
    printf '%s %s\n' "${STEP_STAGE_INDEX[$STEP_ID]}" "$STEP_ID"
  done | sort --numeric-sort
)

# Emit image and cache export steps in execution order
for STEP_ID in $(printf '%s\n' "${!EXPORT_LABEL[@]}" | sort --numeric-sort); do
  DURATION=${STEP_TIME[$STEP_ID]:-unknown}
  LABEL=${EXPORT_LABEL[$STEP_ID]}
  printf '%s\t%s\n' "${LABEL^}" "$DURATION"
done
