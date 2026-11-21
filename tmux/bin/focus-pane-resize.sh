#!/bin/sh

set -u

socket_path=${1:-}
pane_id=${2:-${TMUX_PANE:-}}
window_id=${3:-}

if [ -z "$socket_path" ] || [ -z "$pane_id" ]; then
    exit 0
fi

tmux_cmd()
{
    tmux -S "$socket_path" "$@"
}

if [ -z "$window_id" ]; then
    window_id=$(tmux_cmd display-message -p -t "$pane_id" '#{window_id}' \
        2>/dev/null)
fi

if [ -z "$window_id" ]; then
    exit 0
fi

unlock_window()
{
    tmux_cmd set-option -wu -t "$window_id" @focus-pane-resize-running \
        >/dev/null 2>&1 || :
}

trap unlock_window EXIT
trap 'exit 1' HUP INT TERM

pane_list=$(tmux_cmd list-panes -t "$window_id" \
    -F '#{pane_id} #{pane_left} #{pane_right} #{pane_top} #{pane_bottom}')
window_width=$(tmux_cmd display-message -p -t "$pane_id" '#{window_width}')
window_height=$(tmux_cmd display-message -p -t "$pane_id" '#{window_height}')
current_geometry=$(printf '%s\n' "$pane_list" |
    awk -v current="$pane_id" '$1 == current {print; exit}')

set -- $current_geometry
current_left=$2
current_right=$3
current_top=$4
current_bottom=$5

case "$window_width:$window_height:$current_left:$current_right:$current_top:$current_bottom" in
    ''|*[!0-9:]*)
        exit 0
        ;;
esac

target_width=$((window_width * 75 / 100))
target_height=$((window_height * 75 / 100))
remaining_width=$((window_width - target_width))
remaining_height=$((window_height - target_height))

row_panes=$(printf '%s\n' "$pane_list" |
    awk -v current="$pane_id" \
        -v top="$current_top" -v bottom="$current_bottom" \
        '$1 != current && $4 < bottom && $5 > top {print $1}')
column_panes=$(printf '%s\n' "$pane_list" |
    awk -v current="$pane_id" \
        -v left="$current_left" -v right="$current_right" \
        '$1 != current && $2 < right && $3 > left {print $1}')

row_count=$(printf '%s\n' "$row_panes" | awk 'NF {count++} END {print count + 0}')
column_count=$(printf '%s\n' "$column_panes" |
    awk 'NF {count++} END {print count + 0}')

if [ "$row_count" -gt 0 ]; then
    row_width=$((remaining_width / row_count))
else
    row_width=$target_width
fi

if [ "$column_count" -gt 0 ]; then
    column_height=$((remaining_height / column_count))
else
    column_height=$target_height
fi

if [ "$row_width" -lt 1 ]; then
    row_width=1
fi

if [ "$column_height" -lt 1 ]; then
    column_height=1
fi

# 先调整当前 pane 的同行和同列 pane，让父级边界先腾出目标空间。
for row_pane in $row_panes; do
    tmux_cmd resize-pane -t "$row_pane" -x "$row_width"
done

for column_pane in $column_panes; do
    tmux_cmd resize-pane -t "$column_pane" -y "$column_height"
done

# 最后设置当前 pane，确保目标 pane 的两个尺寸优先满足要求。
tmux_cmd resize-pane -t "$pane_id" -x "$target_width"
tmux_cmd resize-pane -t "$pane_id" -y "$target_height"
