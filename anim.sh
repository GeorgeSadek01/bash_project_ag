#!/bin/bash

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

# Clear screen and set up terminal
clear
stty -echo 2>/dev/null  # Disable input echo
tput civis              # Hide cursor

# Trap to ensure cleanup on exit
cleanup() {
    tput cnorm
    stty echo 2>/dev/null
    echo -e "\n${RESET}"
}
trap cleanup EXIT INT TERM

# Function to center text
center_text() {
    local text="$1"
    local width=$(tput cols)
    local stripped=$(echo -e "$text" | sed 's/\x1b\[[0-9;]*m//g')
    local len=${#stripped}
    local spaces=$(( (width - len) / 2 ))
    printf "%${spaces}s" ""
    echo -e "$text"
}

# Function for typing effect (simplified)
type_text() {
    local text="$1"
    local delay="${2:-0.03}"
    center_text "$text"
}

# Glitch effect function
glitch() {
    local text="$1"
    for i in {1..3}; do
        center_text "$text"
        sleep 0.05
        tput cuu 1
        tput el
        center_text "${RED}$text${RESET}"
        sleep 0.03
        tput cuu 1
        tput el
    done
    center_text "$text"
}

# Animation 1: Matrix-style digital rain intro
echo -e "\n\n\n\n\n"
center_text "${GREEN}${DIM}01001000 01100101 01101100 01101100 01101111${RESET}"
sleep 0.3
tput cuu 1
tput el
center_text "${CYAN}${DIM}▓▒░ Initializing ░▒▓${RESET}"
sleep 0.5

clear
echo -e "\n\n\n\n\n"

# Animation 2: Build the logo with scanline effect
sleep 0.2

# Top border with build effect
width=$(tput cols)
border_width=43
spaces=$(( (width - border_width) / 2 ))
printf "%${spaces}s" ""
echo -ne "${CYAN}${BOLD}"
for char in "  " "╔" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "═" "╗"; do
    echo -n "$char"
    sleep 0.01
done
echo -e "${RESET}"

center_text "${CYAN}${BOLD} ║                                      ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║         ██████╗      ██████╗         ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║        ██╔═══██╗    ██╔════╝         ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║        ████████║    ██║  ███╗        ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║        ██╔═══██╗    ██║   ██║        ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║        ██║   ██║    ╚██████╔╝        ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║        ╚═╝   ╚═╝     ╚═════╝         ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ║                                      ║${RESET}"

# Glitch effect on title reveal
sleep 0.2
glitch "${CYAN}${BOLD} ║           ${WHITE}${BOLD}A & G   D B M S${CYAN}            ║${RESET}"

sleep 0.1
center_text "${CYAN}${BOLD} ║                                      ║${RESET}"
sleep 0.05
center_text "${CYAN}${BOLD} ╚══════════════════════════════════════╝${RESET}"

sleep 0.4

# Animation 3: Enhanced loading bar with percentage
echo ""
type_text "${WHITE}Initializing System...${RESET}" 0.05
echo ""

# Draw loading bar with live updates
bar_length=40
for i in $(seq 1 $bar_length); do
    percent=$(( (i * 100) / bar_length ))
    
    # Build the bar
    bar="["
    for j in $(seq 1 $i); do
        bar="${bar}${GREEN}█${RESET}"
    done
    for j in $(seq $((i+1)) $bar_length); do
        bar="${bar} "
    done
    bar="${bar}] ${percent}%"
    
    # Clear line and redraw
    tput cuu 1 2>/dev/null || echo ""
    tput el
    center_text "$bar"
    sleep 0.04
done

sleep 0.2

# Animation 4: System components with spinner
echo ""
spinners=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")
components=(
    "Database Engine............ "
    "Query Optimizer............ "
    "Storage Manager............ "
    "Transaction Handler........ "
    "Security Module............ "
)

for comp in "${components[@]}"; do
    # Show spinner
    for spin in "${spinners[@]}"; do
        center_text "${comp}${YELLOW}${spin}${RESET}"
        sleep 0.05
        tput cuu 1
        tput el
    done
    # Show checkmark
    center_text "${comp}${GREEN}✓${RESET}"
    sleep 0.15
done

sleep 0.3

# Animation 5: System stats
echo ""
center_text "${DIM}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
center_text "${DIM}${WHITE}Version: 2.0.1 | Build: $(date +%Y%m%d) | Status: ${GREEN}●${WHITE} Online${RESET}"
center_text "${DIM}${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"

sleep 0.4

# Animation 6: Final message with pulse
echo ""
center_text "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
center_text "${WHITE}${BOLD}System Ready${RESET}"
center_text "${YELLOW}${BOLD}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"

sleep 0.3

# Pulsing welcome message with breathing effect
for i in {1..3}; do
    echo ""
    if [ $i -eq 1 ] || [ $i -eq 3 ]; then
        center_text "${CYAN}${BOLD}Welcome to A&G Database Management System${RESET}"
    else
        center_text "${CYAN}Welcome to A&G Database Management System${RESET}"
    fi
    sleep 0.25
    if [ $i -lt 3 ]; then
        tput cuu 2
        tput el
        tput el
    fi
done

echo ""
center_text "${DIM}${WHITE}Press any key to continue...${RESET}"

# Wait for user input
read -n 1 -s 2>/dev/null

echo ""
echo ""