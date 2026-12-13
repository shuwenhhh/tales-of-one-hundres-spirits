#!/bin/zsh
cd "${0:A:h}" || exit 1
exec /opt/homebrew/bin/godot --path "$PWD" res://scenes/opening.tscn
