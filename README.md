# 🔌 Personal API

Query all your life data through a unified CLI & TUI.

## 🚀 Quick Start

### Interactive TUI (Terminal UI)
```bash
neil api tui
# or
cd ~/clawd/projects/personal-api && ./tui.sh
```

### CLI Commands
```bash
neil api /system           # System info
neil api /projects         # Project list
neil api /expenses         # Recent expenses
neil api /expenses/summary # Expense breakdown
neil api /network          # Network status
neil api /backups          # Backup status
neil api /journal          # Journal entries
neil api /snippets         # Code snippets
neil api /search docker    # Search everything
neil api /dashboard        # All data combined
```

## 🖥️ TUI Features

Beautiful terminal dashboard with:
- 📊 Live system stats (CPU, memory, disk, network)
- 📁 Active projects overview
- 💰 Expense summary by category
- 🎨 Clean box-drawing UI
- ⚡ Interactive menu (press 1-7, R to refresh, Q to quit)

## 📡 API Endpoints

| Endpoint | Description | Example |
|----------|-------------|---------|
| `/system` | System info | Hostname, uptime, resources |
| `/projects` | Project list | Active projects with status |
| `/expenses` | Recent expenses | Last N days of spending |
| `/expenses/summary` | Expense stats | Total, count, by category |
| `/links` | Saved links | Recent bookmarks |
| `/snippets` | Code snippets | Search code snippets |
| `/journal` | Journal entries | Recent thoughts |
| `/backups` | Backup status | Last backup runs |
| `/network` | Network status | Host status |
| `/search <query>` | Global search | Search all data |
| `/dashboard` | Everything | Combined data |

## 🎯 Usage Examples

**Morning check:**
```bash
neil api tui
```

**Quick query:**
```bash
neil api /system | jq .
neil api /expenses/summary | jq -r '.data.total'
```

**Pipe to jq:**
```bash
neil api /dashboard | jq '.data.system'
neil api /projects | jq '.data[] | select(.status=="active")'
```

**Integration:**
```bash
# Add to scripts
TEMP=$(neil api /system | jq -r '.data.cpuTemp')
if (( $(echo "$TEMP > 80" | bc -l) )); then
    echo "Warning: CPU hot!"
fi
```

## 🛠️ How It Works

The API queries your project data:
- `~/clawd/projects/expense-tracker/expenses.json`
- `~/clawd/projects/project-tracker/projects.json`
- `~/clawd/projects/snippet-manager/snippets.json`
- `~/clawd/projects/voice-journal/journal.json`
- `~/clawd/projects/backup-reporter/backup-status.json`
- `~/clawd/projects/network-monitor/status.json`

Everything is local, no external services.

## 📸 TUI Screenshot

```
╔════════════════════════════════════════════════════════════════════════════════╗
║              🖥️  NEIL'S PERSONAL API DASHBOARD 🖥️                              ║
╠════════════════════════════════════════════════════════════════════════════════╣
║ 📊 SYSTEM STATUS                                                               ║
║                                                                                ║
║   Host: raspberrypi                                                            ║
║   Uptime: up 1 day, 5 hours                                                    ║
║   Memory: 652Mi/7.6Gi                                                          ║
║   CPU Temp: 72.1°C                                                             ║
╠════════════════════════════════════════════════════════════════════════════════╣
║ 💰 EXPENSE SUMMARY                                                             ║
║                                                                                ║
║   Total: $40.50                                                                ║
║   By Category:                                                                 ║
║     food: $25.50                                                               ║
║     transport: $15.00                                                          ║
╚════════════════════════════════════════════════════════════════════════════════╝
```

---

**Part of the NEIL CLI suite** 🚀
