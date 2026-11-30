#!/usr/bin/env bash
# Script para iniciar o jogo DevOps Mission no Love2D

GAME_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if command -v love >/dev/null 2>&1; then
    exec love "$GAME_DIR" "$@"
elif flatpak info org.love2d.love2d >/dev/null 2>&1; then
    exec flatpak run org.love2d.love2d "$GAME_DIR" "$@"
else
    echo "Erro: LÖVE 2D não foi encontrado no sistema!"
    echo ""
    echo "Para instalar no Fedora, execute:"
    echo "  sudo dnf install love"
    echo ""
    echo "Ou via Flatpak (Flathub):"
    echo "  flatpak install flathub org.love2d.love2d"
    exit 1
fi
