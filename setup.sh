#!/bin/sh
set -eu

# ─── Colors ───
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

info()  { printf "${CYAN}→${NC} %s\n" "$*"; }
ok()    { printf "${GREEN}✓${NC} %s\n" "$*"; }
warn()  { printf "${YELLOW}!${NC} %s\n" "$*"; }
header(){ printf "\n${BOLD}%s${NC}\n" "$*"; }

ask() {
  printf "${CYAN}?${NC} %s" "$1"
  read -r REPLY
}

# ─── Resolve template dir ───
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/templates"

# ─── Project directory ───
PROJECT_DIR="${1:-$(pwd)}"
cd "$PROJECT_DIR"

header "Claude Project Template Setup"
echo "目標目錄: $PROJECT_DIR"
echo ""

# ─── Questions ───
ask "專案名稱: "; PROJECT_NAME="$REPLY"
ask "一行描述: "; PROJECT_DESC="$REPLY"
ask "技術棧 (e.g. TypeScript, Rust, Python): "; TECH_STACK="$REPLY"

echo ""
header "選擇要產生的模組"

echo "  Rules 選項："
echo "    1) 全部 (coding-style, git-workflow, security, testing, performance, patterns, hooks, agents)"
echo "    2) 精選 (coding-style, git-workflow, security, testing)"
echo "    3) 不要"
ask "Rules [1/2/3] (default: 2): "; RULES_CHOICE="${REPLY:-2}"

echo ""
echo "  Agents 選項："
echo "    1) 全部 (planner, architect, code-reviewer, security-reviewer, tdd-guide, build-error-resolver, e2e-runner, refactor-cleaner, doc-updater, database-reviewer)"
echo "    2) 精選 (planner, code-reviewer, security-reviewer)"
echo "    3) 不要"
ask "Agents [1/2/3] (default: 2): "; AGENTS_CHOICE="${REPLY:-2}"

echo ""
ask "啟用 OpenSpec? [Y/n] (default: Y): "; OPENSPEC_CHOICE="${REPLY:-Y}"
ask "建立專案級 skills 目錄? [Y/n] (default: Y): "; SKILLS_CHOICE="${REPLY:-Y}"

# ─── Lowercase helper ───
to_lower() { echo "$1" | tr '[:upper:]' '[:lower:]'; }

# ─── Generate ───
echo ""
header "開始產生..."

# --- Determine selections ---
RULES_LIST=""
RULES_TABLE=""
case "$RULES_CHOICE" in
  1)
    RULES_LIST="coding-style git-workflow security testing performance patterns hooks agents"
    RULES_TABLE="---

## Rules

Detailed guidelines in \`rules/\`:

| Rule | Contents |
|------|----------|
| coding-style.md | Immutability, file organization, error handling |
| git-workflow.md | Commit format, PR workflow |
| security.md | Security checks, secret management |
| testing.md | TDD workflow, coverage requirement |
| performance.md | Model selection, context management |
| patterns.md | API response, repository patterns |
| hooks.md | Hooks system |
| agents.md | Agent orchestration |"
    ;;
  2)
    RULES_LIST="coding-style git-workflow security testing"
    RULES_TABLE="---

## Rules

Detailed guidelines in \`rules/\`:

| Rule | Contents |
|------|----------|
| coding-style.md | Immutability, file organization, error handling |
| git-workflow.md | Commit format, PR workflow |
| security.md | Security checks, secret management |
| testing.md | TDD workflow, coverage requirement |"
    ;;
  3) ;;
esac

AGENTS_LIST=""
AGENTS_TABLE=""
case "$AGENTS_CHOICE" in
  1)
    AGENTS_LIST="planner architect code-reviewer security-reviewer tdd-guide build-error-resolver e2e-runner refactor-cleaner doc-updater database-reviewer"
    AGENTS_TABLE="---

## Agents

Located in \`agents/\`:

| Agent | Purpose |
|-------|---------|
| planner | Feature implementation planning |
| architect | System design and architecture |
| code-reviewer | Code review for quality/security |
| security-reviewer | Security vulnerability analysis |
| tdd-guide | Test-driven development |
| build-error-resolver | Build error resolution |
| e2e-runner | Playwright E2E testing |
| refactor-cleaner | Dead code cleanup |
| doc-updater | Documentation updates |
| database-reviewer | PostgreSQL/Supabase review |"
    ;;
  2)
    AGENTS_LIST="planner code-reviewer security-reviewer"
    AGENTS_TABLE="---

## Agents

Located in \`agents/\`:

| Agent | Purpose |
|-------|---------|
| planner | Feature implementation planning |
| code-reviewer | Code review for quality/security |
| security-reviewer | Security vulnerability analysis |"
    ;;
  3) ;;
esac

# --- CLAUDE.md ---
cat > CLAUDE.md << CLAUDEEOF
# ${PROJECT_NAME}

${PROJECT_DESC}

## Tech Stack

${TECH_STACK}

## Project-Specific Rules

- 繼承全局規則（~/.claude/rules/），以下為專案覆寫
- 專案特定的 conventions 寫在這裡

${RULES_TABLE}

${AGENTS_TABLE}

---

## Memory

專案級記憶放在 \`.claude/memory/\`，用於：
- 架構決策和 ADR
- 專案進度和里程碑
- 專案特定的 feedback

全局設定（工具、偏好）在 \`~/.claude/projects/\` memory 目錄
CLAUDEEOF
ok "CLAUDE.md"

# --- .claude/memory ---
mkdir -p .claude/memory
cat > .claude/memory/MEMORY.md << 'MEMEOF'
# Project Memory Index

## Architecture
<!-- - [ADR Name](architecture_adr_name.md) — one-line summary -->

## Progress
<!-- - [Sprint/Milestone](progress_sprint.md) — one-line summary -->

## Feedback
<!-- - [Feedback Topic](feedback_topic.md) — one-line summary -->
MEMEOF
ok ".claude/memory/MEMORY.md"

# --- .claude/settings.local.json ---
cat > .claude/settings.local.json << 'SETTINGSEOF'
{
  "permissions": {
    "allow": []
  }
}
SETTINGSEOF
ok ".claude/settings.local.json"

# --- Rules ---
if [ -n "$RULES_LIST" ]; then
  mkdir -p rules
  for rule in $RULES_LIST; do
    src="$TEMPLATE_DIR/rules/${rule}.md"
    if [ -f "$src" ]; then
      cp "$src" "rules/${rule}.md"
    else
      global_src="$HOME/.claude/rules/${rule}.md"
      if [ -f "$global_src" ]; then
        cp "$global_src" "rules/${rule}.md"
      else
        warn "Rule template not found: ${rule}.md (skipped)"
      fi
    fi
  done
  count=$(echo $RULES_LIST | wc -w | tr -d ' ')
  ok "rules/ ($count files)"
fi

# --- Agents ---
if [ -n "$AGENTS_LIST" ]; then
  mkdir -p agents
  for agent in $AGENTS_LIST; do
    src="$TEMPLATE_DIR/agents/${agent}.md"
    if [ -f "$src" ]; then
      cp "$src" "agents/${agent}.md"
    else
      global_src="$HOME/.claude/agents/${agent}.md"
      if [ -f "$global_src" ]; then
        cp "$global_src" "agents/${agent}.md"
      else
        warn "Agent template not found: ${agent}.md (skipped)"
      fi
    fi
  done
  count=$(echo $AGENTS_LIST | wc -w | tr -d ' ')
  ok "agents/ ($count files)"
fi

# --- OpenSpec ---
if [ "$(to_lower "$OPENSPEC_CHOICE")" = "y" ]; then
  mkdir -p openspec
  touch openspec/.gitkeep
  ok "openspec/"
fi

# --- Skills ---
if [ "$(to_lower "$SKILLS_CHOICE")" = "y" ]; then
  mkdir -p skills
  touch skills/.gitkeep
  ok "skills/"
fi

# --- .gitignore additions ---
if [ ! -f .gitignore ]; then
  cat > .gitignore << 'GIEOF'
# Claude Code
.claude/settings.local.json
.claude/memory/*.md
!.claude/memory/MEMORY.md
GIEOF
else
  if ! grep -q "Claude Code" .gitignore 2>/dev/null; then
    cat >> .gitignore << 'GIEOF'

# Claude Code
.claude/settings.local.json
.claude/memory/*.md
!.claude/memory/MEMORY.md
GIEOF
  fi
fi
ok ".gitignore"

# ─── Summary ───
echo ""
header "Setup 完成！"
echo ""
echo "  專案: $PROJECT_NAME"
echo "  描述: $PROJECT_DESC"
echo "  技術棧: $TECH_STACK"
echo ""
echo "  產生的結構："
find . -not -path './.git/*' -not -path './node_modules/*' -not -name '.DS_Store' -not -name '.gitkeep' \
  \( -name '*.md' -o -name '*.json' -o -name '.gitignore' \) | sort | while read -r line; do
    echo "    $line"
  done
echo ""
info "下一步："
echo "  1. 編輯 CLAUDE.md 加入專案特定規則"
echo "  2. 如果需要 OpenSpec: openspec init . --tools claude"
echo "  3. 開始開發！"
