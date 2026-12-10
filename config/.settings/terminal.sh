if [ "$1" == "--new" ]; then
  ghostty
  exit
fi

address=$(hyprctl clients -j | jq -r '.[] | select(.class=="com.mitchellh.ghostty") | .address' | head -n1)

if [ -n "$address" ]; then
   hyprctl eval "hl.dispatch(hl.dsp.focus({ window = \"address:$address\" }))"
  exit
fi

ghostty
