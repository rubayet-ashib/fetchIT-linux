#!/bin/bash

# Define ANSI escape codes
BOLD="\033[1m"
RED="\033[31;1m"
GREEN="\033[32;1m"
BLUE="\033[34;1m"
CYAN="\033[36;1m"
RESET="\033[0m"

# Define banner
banner() {
    clear

    echo -e "${CYAN}${BOLD}"
    echo "  ============================="
    echo " |           FetchIT           |"
    echo "  ============================="
    echo -e "${RESET}"
}

# Define pause
pause() {
    echo
    read -p "Press ENTER to continue..."
}

# Define success
success() {
    echo -e "${GREEN}$1${RESET}"
}

# Define error
error() {
    echo -e "${RED}$1${RESET}"
}

# Define info
info() {
    echo -e "${BLUE}$1${RESET}"
}