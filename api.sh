#!/bin/bash
# 🔌 Personal API for Neil
# A simple REST-like interface to query your life data
# Usage: ./api.sh <endpoint> [params]

SCRIPT_DIR="$(dirname "$0")"
PROJECTS_DIR="/home/neil/clawd/projects"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Output as JSON
json_response() {
    local status="$1"
    local data="$2"
    echo "{\"status\":\"$status\",\"data\":$data,\"timestamp\":\"$(date -Iseconds)\"}"
}

# Get system info
get_system() {
    local hostname=$(hostname)
    local uptime=$(uptime -p)
    local memory=$(free -h | awk '/Mem:/{print $3"/"$2}')
    local disk=$(df -h / | awk 'NR==2{print $3"/"$2}')
    local cpu_temp=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null | awk '{printf "%.1f", $1/1000}')
    local load=$(cat /proc/loadavg | awk '{print $1}')
    local local_ip=$(hostname -I | awk '{print $1}')
    local tailscale_ip=$(tailscale ip -4 2>/dev/null || echo "null")
    
    cat << EOF
{
  "hostname": "$hostname",
  "uptime": "$uptime",
  "memory": "$memory",
  "disk": "$disk",
  "cpuTemp": "$cpu_temp",
  "load": "$load",
  "localIp": "$local_ip",
  "tailscaleIp": "$tailscale_ip"
}
EOF
}

# Get projects summary
get_projects() {
    if [ -f "$PROJECTS_DIR/project-tracker/projects.json" ]; then
        jq '.projects | map({id, name, status, priority})' "$PROJECTS_DIR/project-tracker/projects.json"
    else
        echo "[]"
    fi
}

# Get recent expenses
get_expenses() {
    local days="${1:-30}"
    if [ -f "$PROJECTS_DIR/expense-tracker/expenses.json" ]; then
        local since=$(date -d "-$days days" +%Y-%m-%d 2>/dev/null || date -v-${days}d +%Y-%m-%d)
        jq --arg since "$since" '.expenses | map(select(.date >= $since))' "$PROJECTS_DIR/expense-tracker/expenses.json"
    else
        echo "[]"
    fi
}

# Get expense summary
get_expense_summary() {
    if [ -f "$PROJECTS_DIR/expense-tracker/expenses.json" ]; then
        jq '{
            total: (.expenses | map(.amount) | add // 0),
            count: (.expenses | length),
            byCategory: (.expenses | group_by(.category) | map({category: .[0].category, total: (map(.amount) | add)}))
        }' "$PROJECTS_DIR/expense-tracker/expenses.json"
    else
        echo "{\"total\":0,\"count\":0,\"byCategory\":[]}"
    fi
}

# Get saved links
get_links() {
    local query="$1"
    if [ -f "$PROJECTS_DIR/link-saver/links.json" ]; then
        if [ -n "$query" ]; then
            jq --arg q "$query" '.links | map(select(.title + .summary + (.tags | join(" ")) | ascii_downcase | contains($q | ascii_downcase)))' "$PROJECTS_DIR/link-saver/links.json"
        else
            jq '.links | sort_by(.timestamp) | reverse | .[0:10]' "$PROJECTS_DIR/link-saver/links.json"
        fi
    else
        echo "[]"
    fi
}

# Get snippets
get_snippets() {
    local query="$1"
    if [ -f "$PROJECTS_DIR/snippet-manager/snippets.json" ]; then
        if [ -n "$query" ]; then
            jq --arg q "$query" '.snippets | map(select(.name + .description + (.tags | join(" ")) | ascii_downcase | contains($q | ascii_downcase)))' "$PROJECTS_DIR/snippet-manager/snippets.json"
        else
            jq '.snippets' "$PROJECTS_DIR/snippet-manager/snippets.json"
        fi
    else
        echo "[]"
    fi
}

# Get journal entries
get_journal() {
    local days="${1:-7}"
    if [ -f "$PROJECTS_DIR/voice-journal/journal.json" ]; then
        local since=$(date -d "-$days days" +%Y-%m-%d 2>/dev/null || date -v-${days}d +%Y-%m-%d)
        jq --arg since "$since" '.entries | map(select(.date >= $since)) | sort_by(.timestamp) | reverse' "$PROJECTS_DIR/voice-journal/journal.json"
    else
        echo "[]"
    fi
}

# Get backup status
get_backups() {
    if [ -f "$PROJECTS_DIR/backup-reporter/backup-status.json" ]; then
        jq '.runs | sort_by(.timestamp) | reverse | .[0:10]' "$PROJECTS_DIR/backup-reporter/backup-status.json"
    else
        echo "[]"
    fi
}

# Get network status
get_network() {
    if [ -f "$PROJECTS_DIR/network-monitor/status.json" ]; then
        cat "$PROJECTS_DIR/network-monitor/status.json"
    else
        echo "{}"
    fi
}

# Search everything
search_all() {
    local query="$1"
    
    if [ -z "$query" ]; then
        echo '{"error": "Query required"}'
        return 1
    fi
    
    local results='{}'
    
    # Search links
    if [ -f "$PROJECTS_DIR/link-saver/links.json" ]; then
        local links=$(jq --arg q "$query" '[.links[] | select(.title + .summary | ascii_downcase | contains($q | ascii_downcase))] | .[0:5]' "$PROJECTS_DIR/link-saver/links.json")
        results=$(echo "$results" | jq --argjson links "$links" '. + {links: $links}')
    fi
    
    # Search snippets
    if [ -f "$PROJECTS_DIR/snippet-manager/snippets.json" ]; then
        local snippets=$(jq --arg q "$query" '[.snippets[] | select(.name + .description | ascii_downcase | contains($q | ascii_downcase))] | .[0:5]' "$PROJECTS_DIR/snippet-manager/snippets.json")
        results=$(echo "$results" | jq --argjson snippets "$snippets" '. + {snippets: $snippets}')
    fi
    
    # Search journal
    if [ -f "$PROJECTS_DIR/voice-journal/journal.json" ]; then
        local journal=$(jq --arg q "$query" '[.entries[] | select(.content // .transcript | ascii_downcase | contains($q | ascii_downcase))] | .[0:5]' "$PROJECTS_DIR/voice-journal/journal.json")
        results=$(echo "$results" | jq --argjson journal "$journal" '. + {journal: $journal}')
    fi
    
    echo "$results"
}

# Get everything (dashboard data)
get_dashboard() {
    cat << EOF
{
  "system": $(get_system),
  "projects": $(get_projects),
  "expenseSummary": $(get_expense_summary),
  "recentLinks": $(get_links | jq '.[0:5]'),
  "network": $(get_network),
  "recentBackups": $(get_backups | jq '.[0:3]')
}
EOF
}

# Main router
case "$1" in
    /system|system)
        json_response "ok" "$(get_system)"
        ;;
    /projects|projects)
        json_response "ok" "$(get_projects)"
        ;;
    /expenses|expenses)
        json_response "ok" "$(get_expenses "$2")"
        ;;
    /expenses/summary|expenses-summary)
        json_response "ok" "$(get_expense_summary)"
        ;;
    /links|links)
        json_response "ok" "$(get_links "$2")"
        ;;
    /snippets|snippets)
        json_response "ok" "$(get_snippets "$2")"
        ;;
    /journal|journal)
        json_response "ok" "$(get_journal "$2")"
        ;;
    /backups|backups)
        json_response "ok" "$(get_backups)"
        ;;
    /network|network)
        json_response "ok" "$(get_network)"
        ;;
    /search|search)
        json_response "ok" "$(search_all "$2")"
        ;;
    /dashboard|dashboard)
        json_response "ok" "$(get_dashboard)"
        ;;
    *)
        echo -e "${CYAN}🔌 Personal API${NC}"
        echo ""
        echo "Endpoints:"
        echo "  /system           - System info"
        echo "  /projects         - Project list"
        echo "  /expenses [days]  - Recent expenses"
        echo "  /expenses/summary - Expense summary"
        echo "  /links [query]    - Saved links"
        echo "  /snippets [query] - Code snippets"
        echo "  /journal [days]   - Journal entries"
        echo "  /backups          - Backup status"
        echo "  /network          - Network status"
        echo "  /search <query>   - Search everything"
        echo "  /dashboard        - All data combined"
        echo ""
        echo "Examples:"
        echo "  ./api.sh /system"
        echo "  ./api.sh /expenses 7"
        echo "  ./api.sh /search docker"
        echo ""
        echo "HTTP server (optional):"
        echo "  python3 -m http.server 8080  # Then use curl"
        ;;
esac
