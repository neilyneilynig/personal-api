#!/bin/bash
# 🖥️ Personal API - Terminal UI
# Beautiful interactive dashboard

API_SCRIPT="$(dirname "$0")/api.sh"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

# Box drawing
draw_box() {
    local width=$1
    local title=$2
    
    echo -e "${CYAN}╔$(printf '═%.0s' $(seq 1 $((width-2))))╗${NC}"
    if [ -n "$title" ]; then
        local padding=$(( (width - ${#title} - 4) / 2 ))
        printf "${CYAN}║${NC}%*s${BOLD}${WHITE} %s ${NC}%*s${CYAN}║${NC}\n" $padding "" "$title" $padding ""
        echo -e "${CYAN}╠$(printf '═%.0s' $(seq 1 $((width-2))))╣${NC}"
    fi
}

draw_box_end() {
    local width=$1
    echo -e "${CYAN}╚$(printf '═%.0s' $(seq 1 $((width-2))))╝${NC}"
}

draw_line() {
    local text=$1
    local width=80
    printf "${CYAN}║${NC} %-$((width-4))s ${CYAN}║${NC}\n" "$text"
}

# Main dashboard
show_dashboard() {
    clear
    local width=80
    
    # Header
    echo ""
    echo -e "${BOLD}${CYAN}╔════════════════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}              ${BOLD}${WHITE}🖥️  NEIL'S PERSONAL API DASHBOARD 🖥️${NC}                         ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}╠════════════════════════════════════════════════════════════════════════════════╣${NC}"
    
    # System info
    local sys_data=$("$API_SCRIPT" /system 2>/dev/null | jq -r '.data')
    
    echo -e "${CYAN}║${NC} ${BOLD}${PURPLE}📊 SYSTEM STATUS${NC}                                                            ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    
    local hostname=$(echo "$sys_data" | jq -r '.hostname')
    local uptime=$(echo "$sys_data" | jq -r '.uptime')
    local memory=$(echo "$sys_data" | jq -r '.memory')
    local disk=$(echo "$sys_data" | jq -r '.disk')
    local cpu=$(echo "$sys_data" | jq -r '.cpuTemp')
    local load=$(echo "$sys_data" | jq -r '.load')
    local local_ip=$(echo "$sys_data" | jq -r '.localIp')
    local ts_ip=$(echo "$sys_data" | jq -r '.tailscaleIp')
    
    printf "${CYAN}║${NC}   ${YELLOW}Host:${NC} %-68s ${CYAN}║${NC}\n" "$hostname"
    printf "${CYAN}║${NC}   ${YELLOW}Uptime:${NC} %-66s ${CYAN}║${NC}\n" "$uptime"
    printf "${CYAN}║${NC}   ${YELLOW}Memory:${NC} %-66s ${CYAN}║${NC}\n" "$memory"
    printf "${CYAN}║${NC}   ${YELLOW}Disk:${NC} %-68s ${CYAN}║${NC}\n" "$disk"
    printf "${CYAN}║${NC}   ${YELLOW}CPU Temp:${NC} %-62s ${CYAN}║${NC}\n" "${cpu}°C"
    printf "${CYAN}║${NC}   ${YELLOW}Load:${NC} %-68s ${CYAN}║${NC}\n" "$load"
    printf "${CYAN}║${NC}   ${YELLOW}Local IP:${NC} %-64s ${CYAN}║${NC}\n" "$local_ip"
    printf "${CYAN}║${NC}   ${YELLOW}Tailscale:${NC} %-63s ${CYAN}║${NC}\n" "$ts_ip"
    
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}╠════════════════════════════════════════════════════════════════════════════════╣${NC}"
    
    # Projects
    echo -e "${CYAN}║${NC} ${BOLD}${BLUE}📁 ACTIVE PROJECTS${NC}                                                          ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    
    local projects=$("$API_SCRIPT" /projects 2>/dev/null | jq -r '.data')
    if [ -n "$projects" ] && [ "$projects" != "null" ]; then
        echo "$projects" | jq -r '.[] | "  \(.name) [\(.status)] - \(.priority)"' | head -5 | while read line; do
            printf "${CYAN}║${NC}   ${GREEN}•${NC} %-72s ${CYAN}║${NC}\n" "$line"
        done
    else
        printf "${CYAN}║${NC}   ${DIM}No projects tracked yet${NC}                                                   ${CYAN}║${NC}\n"
    fi
    
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}╠════════════════════════════════════════════════════════════════════════════════╣${NC}"
    
    # Expenses
    echo -e "${CYAN}║${NC} ${BOLD}${GREEN}💰 EXPENSE SUMMARY${NC}                                                         ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    
    local exp_data=$("$API_SCRIPT" /expenses/summary 2>/dev/null | jq -r '.data')
    if [ -n "$exp_data" ] && [ "$exp_data" != "null" ]; then
        local total=$(echo "$exp_data" | jq -r '.total')
        local count=$(echo "$exp_data" | jq -r '.count')
        printf "${CYAN}║${NC}   ${YELLOW}Total:${NC} \$%-66s ${CYAN}║${NC}\n" "$total"
        printf "${CYAN}║${NC}   ${YELLOW}Transactions:${NC} %-60s ${CYAN}║${NC}\n" "$count"
        
        echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}   ${DIM}By Category:${NC}                                                               ${CYAN}║${NC}"
        
        echo "$exp_data" | jq -r '.byCategory[] | "    \(.category): $\(.total)"' | while read line; do
            printf "${CYAN}║${NC}   %-74s ${CYAN}║${NC}\n" "$line"
        done
    else
        printf "${CYAN}║${NC}   ${DIM}No expenses tracked yet${NC}                                                   ${CYAN}║${NC}\n"
    fi
    
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}╠════════════════════════════════════════════════════════════════════════════════╣${NC}"
    
    # Menu
    echo -e "${CYAN}║${NC} ${BOLD}${WHITE}COMMANDS${NC}                                                                     ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}   ${CYAN}1${NC} System       ${CYAN}2${NC} Projects      ${CYAN}3${NC} Expenses      ${CYAN}4${NC} Network              ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}   ${CYAN}5${NC} Backups      ${CYAN}6${NC} Journal       ${CYAN}7${NC} Snippets      ${CYAN}R${NC} Refresh              ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}   ${CYAN}Q${NC} Quit                                                                    ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}                                                                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Show specific endpoint
show_endpoint() {
    local endpoint=$1
    local title=$2
    
    clear
    echo ""
    draw_box 80 "$title"
    echo ""
    
    "$API_SCRIPT" "$endpoint" 2>/dev/null | jq -r '.data' | jq -C '.'
    
    echo ""
    draw_box_end 80
    echo ""
    echo -e "${DIM}Press any key to return...${NC}"
    read -n 1 -s
}

# Interactive mode
interactive() {
    while true; do
        show_dashboard
        read -n 1 -s choice
        
        case "$choice" in
            1)
                show_endpoint "/system" "SYSTEM INFO"
                ;;
            2)
                show_endpoint "/projects" "PROJECTS"
                ;;
            3)
                show_endpoint "/expenses" "EXPENSES"
                ;;
            4)
                show_endpoint "/network" "NETWORK STATUS"
                ;;
            5)
                show_endpoint "/backups" "BACKUP STATUS"
                ;;
            6)
                show_endpoint "/journal" "JOURNAL ENTRIES"
                ;;
            7)
                show_endpoint "/snippets" "CODE SNIPPETS"
                ;;
            r|R)
                continue
                ;;
            q|Q)
                clear
                echo ""
                echo -e "${GREEN}👋 Goodbye!${NC}"
                echo ""
                exit 0
                ;;
        esac
    done
}

# Main
if [ "$1" = "--once" ]; then
    show_dashboard
else
    interactive
fi
