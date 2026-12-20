#!/usr/bin/env bash
# Status bar segments for tmux.conf. Each subcommand prints one styled
# segment, or nothing at all when it has nothing worth showing.
#
#   status.sh git <icon> <dir>   branch (30 chars at most), * when dirty,
#                                ↑n ↓n vs upstream
#   status.sh kube <icon>        current kubectl context, red on prod
#   status.sh battery <icon>     only on battery power at 80% or less

PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"

# Colours come from tmux.conf, which passes its Catppuccin Mocha palette in the
# environment: BASE SURFACE0 TEXT SUBTEXT GREEN PEACH BLUE RED.

# segment <icon colour> <icon> <body>: a quiet surface block with a coloured
# icon, preceded by a one-cell gap. The body may carry its own #[fg=...].
segment() {
  printf '#[bg=%s] #[bg=%s,fg=%s,nobold] %s #[fg=%s]%s ' \
    "$BASE" "$SURFACE0" "$1" "$2" "$TEXT" "$3"
}

git_segment() {
  local icon=$1 dir=$2 out line oid head ahead=0 behind=0 dirty="" body
  # --no-optional-locks: never hold index.lock under a git command you run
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
  name=${ctx##*/} # EKS contexts are ARNs: keep the cluster name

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
