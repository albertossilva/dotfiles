#!/usr/bin/env bash
set -euo pipefail

wallpaper="${1:?Usage: sh choose_pallete.sh <wallpaper>}"
printf -v whole_line "%-45s" " "

make_row() {
    local palette="$1"
    local output color row
    local -a colors

    wallust run "$wallpaper" \
        --skip-sequences \
        --no-hooks \
        --config-file "$HOME/.config/wallust/wallust_selector.toml" \
        --quiet \
        --palette "$palette"

    output=$(head -n 18 "$HOME/.cache/wal/selector")

    mapfile -t colors < <(
        grep -E '^#[[:xdigit:]]{6}$' <<< "$output"
    )

    background="${colors[16]}"
    foreground="${colors[17]}"

    printf -v padded_palette "%-44s" "$palette"

    row="<span background='$background' foreground='$foreground'>"
    row+="<big> $padded_palette&#10;  "

    for i in {0..15}; do
      [[ $i -eq 8 ]] && row+="   &#10;  "

      color="${colors[$i]}"
      row+="<span foreground='$color'>■■■■ </span>"
    done

    row+="   &#10;$whole_line</big></span>"
    printf '%s\n' "$row"
}

palettes=(
  salience-dark-balanced
  dark
  softdark
  salience-light-balanced
  light
  softlight
)

rows=()

for palette in "${palettes[@]}"; do
    rows+=("$(make_row "$palette")")
done

selected_index=$(
    printf '%s\n' "${rows[@]}" |
        rofi -dmenu \
            -markup-rows \
            -eh 5 \
            -config ~/.config/rofi/config-one-column.rasi \
) || exit 0

palette="${palettes[$selected_index]}"

