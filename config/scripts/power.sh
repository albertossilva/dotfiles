#!/bin/bash
if [[ "$1" == "logout" ]]; then
  hyprshutdown
fi

if [[ "$1" == "lock" ]]; then
  echo ":: Lock"
  hyprlock --grace 20
fi

if [[ "$1" == "reboot" ]]; then
  systemctl reboot
fi

if [[ "$1" == "shutdown" ]]; then
  systemctl poweroff
fi

if [[ "$1" == "suspend" ]]; then
  systemctl suspend -i
fi

if [[ "$1" == "hibernate" ]]; then
  sleep 1; 
  systemctl hibernate
fi
