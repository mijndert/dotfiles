#!/usr/bin/env bash
PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

segment() {
  printf '#[bg=%s] #[fg=%s]\356\202\266#[bg=%s,fg=%s,nobold] %s #[fg=%s]%s #[bg=%s,fg=%s,nobold]\356\202\264' \
    "$BASE" "$SURFACE0" "$SURFACE0" "$1" "$2" "$TEXT" "$3" "$BASE" "$SURFACE0"
}

git_segment() {
  local icon=$1 dir=$2 out line oid head ahead=0 behind=0 dirty="" body
  out=$(git --no-optional-locks -C "$dir" status --porcelain=v2 --branch 2>/dev/null) || return 0

  while IFS= read -r line; do
    case $line in
      '# branch.oid '*)  oid=${line#\# branch.oid } ;;
      '# branch.head '*) head=${line#\# branch.head } ;;
      '# branch.ab '*)
        line=${line#\# branch.ab +}
        ahead=${line%% *}
        behind=${line##*-}
        ;;
      '#'*) ;;
      ?*) dirty=1 ;;
    esac
  done <<<"$out"

  [ "$head" = "(detached)" ] && head=${oid:0:7}
  [ -n "$head" ] || return 0
  [ "${#head}" -gt 30 ] && head="${head:0:29}…"

  body=$head
  [ -n "$dirty" ] && body+="#[fg=$PEACH]*"
  [ "$ahead" -gt 0 ] && body+=" #[fg=$SUBTEXT]↑$ahead"
  [ "$behind" -gt 0 ] && body+=" #[fg=$SUBTEXT]↓$behind"
  segment "$GREEN" "$icon" "$body"
}

kube_segment() {
  local icon=$1 ctx name
  ctx=$(kubectl config current-context 2>/dev/null) || return 0
  [ -n "$ctx" ] || return 0
  name=${ctx##*/}

  case $(tr '[:upper:]' '[:lower:]' <<<"$name") in
    *nonprod* | *non-prod* | *preprod* | *pre-prod*) segment "$BLUE" "$icon" "$name" ;;
    *prod*) segment "$RED" "$icon" "#[fg=$RED,bold]$name" ;;
    *) segment "$BLUE" "$icon" "$name" ;;
  esac
}

battery_segment() {
  local icon=$1 batt pct color=$SUBTEXT
  batt=$(pmset -g batt 2>/dev/null) || return 0
  case $batt in *"'Battery Power'"*) ;; *) return 0 ;; esac

  pct=$(grep -Eo '[0-9]+%' <<<"$batt" | head -1)
  pct=${pct%\%}
  [ -n "$pct" ] && [ "$pct" -le 80 ] || return 0

  if [ "$pct" -le 15 ]; then
    color=$RED
  elif [ "$pct" -le 30 ]; then
    color=$PEACH
  fi
  segment "$color" "$icon" "#[fg=$color]$pct%"
}

case $1 in
  git) git_segment "$2" "$3" ;;
  kube) kube_segment "$2" ;;
  battery) battery_segment "$2" ;;
esac
