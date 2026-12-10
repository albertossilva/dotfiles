#!/bin/bash

if [ -z $1 ] ;then
    echo "Usage: wallpaper.sh <wallpaper_path>"
    exit 1
fi

wallpaper=$1

config="$HOME/.dotfiles/config/hypr/hyprpaper.conf"
sed -i "s|^\([[:space:]]*path[[:space:]]*=[[:space:]]*\).*|\1$wallpaper|" "$config"
hyprctl hyprpaper wallpaper ", $wallpaper, cover"

echo ":: Execute wallust with $wallpaper."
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

    optionPalette="<span background='$background' foreground='$foreground'>"
    optionPalette+="<big> $padded_palette&#10;  "

    for i in {0..15}; do
      [[ $i -eq 8 ]] && optionPalette+="   &#10;  "

      color="${colors[$i]}"
      optionPalette+="<span foreground='$color'>■■■■ </span>"
    done

    optionPalette+="   &#10;$whole_line</big></span>"
    printf '%s\n' "$optionPalette"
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
            -format i \
            -eh 5 \
            -config ~/.config/rofi/config-one-column.rasi \
) || exit 0

echo ":: Applying palette $selected_index"
palette="${palettes[$selected_index]}"
echo ":: Applying palette $palette"

wallust run $wallpaper --palette "$palette"

echo "\n:: Applying theme"
pkill -9 walker
hyprctl dispatch 'hl.dsp.exec_cmd("walker --gapplication-service")'

generated_versions="$HOME/.cache/generated"
blurred_wallpaper="$HOME/.cache/blurred_wallpaper.png"
square_wallpaper="$HOME/.cache/square_wallpaper.png"
rasi_file="$HOME/.cache/current_wallpaper.rasi"
blur_file="$HOME/.config/.settings/blur.sh"
blur="50x30"
blur=$(cat $blur_file)

echo ":: Guaranteeing generated folder"
# Create folder with generated versions of wallpaper if not exists
if [ ! -d $generated_versions ] ;then
    mkdir $generated_versions
fi

echo ":: Generate new cached wallpaper blur-$blur-$wallpaper_filename with blur $blur"
magick $wallpaper -resize 75% $blurred_wallpaper
echo ":: Resized to 75%"
if [ ! "$blur" == "0x0" ] ;then
    magick $blurred_wallpaper -blur $blur $blurred_wallpaper
    cp $blurred_wallpaper $generated_versions/blur-$blur-$wallpaper_filename.png
    echo ":: Blurred"
fi
cp $generated_versions/blur-$blur-$wallpaper_filename.png $blurred_wallpaper


# ----------------------------------------------------- 
# Created square wallpaper
# -----------------------------------------------------

echo ":: Generate new cached wallpaper square-$wallpaper_filename"
magick $wallpaper -gravity Center -extent 1:1 $square_wallpaper
cp $square_wallpaper $generated_versions/square-$wallpaper_filename.png

# ----------------------------------------------------- 
# Create background for rofi
# ----------------------------------------------------- 

if [ ! -f $rasi_file ] ;then
    touch $rasi_file
fi
echo "* {" > "$rasi_file"
echo "  current-image: url(\"$blurred_wallpaper\", HEIGHT);" >> "$rasi_file"
echo "  wallpaper-both: url(\"$square_wallpaper\", BOTH);" >> "$rasi_file"
echo "  wallpaper-height: url(\"$square_wallpaper\", HEIGHT);" >> "$rasi_file"
echo "  wallpaper-width: url(\"$square_wallpaper\", WIDTH);" >> "$rasi_file"
echo "}" >> "$rasi_file"

echo ":: Done"
