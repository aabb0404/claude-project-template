# Claude Project Template

專案級 Claude Code 設定 scaffold 工具。透過互動式腳本快速建立統一的專案結構。

## Quick Start

```bash
# 在你的專案目錄執行
curl -fsSL https://raw.githubusercontent.com/aabb0404/claude-project-template/main/setup.sh | bash
```

或 clone 後執行：

```bash
git clone https://github.com/aabb0404/claude-project-template.git
cd your-project
bash ../claude-project-template/setup.sh
```

## 產生的結構

```
your-project/
├── CLAUDE.md                     # 專案級指令
├── .claude/
│   ├── settings.local.json       # 專案級 permissions
│   └── memory/
│       └── MEMORY.md             # Per-project memory index
├── rules/                        # 專案級規則（選配）
│   ├── coding-style.md
│   ├── git-workflow.md
│   ├── security.md
│   ├── testing.md
│   └── ...
├── agents/                       # 專案級 sub-agents（選配）
│   ├── planner.md
│   ├── code-reviewer.md
│   └── ...
├── openspec/                     # Spec-driven development（選配）
│   └── .gitkeep
└── skills/                       # 專案級 skills（選配）
    └── .gitkeep
```

## Setup 會問什麼

| 問題 | 說明 |
|------|------|
| Project name | 專案名稱 |
| Description | 一行專案描述 |
| Tech stack | 技術棧（TypeScript, Rust, Go, Python...） |
| Rules | 要哪些規則？全部 / 精選 / 不要 |
| Agents | 要哪些 agent？全部 / 精選 / 不要 |
| OpenSpec | 要不要 spec-driven dev 結構 |
| Skills | 要不要專案級 skills 目錄 |

## 設計原則

- **全局 vs 專案**：全局設定（`~/.claude/`）處理通用規則和偏好，專案設定處理專案特定的覆寫和記憶
- **不重複**：專案 rules/agents 是全局的子集或覆寫，不是複製
- **記憶分離**：全局 memory 放工具設定和偏好，專案 memory 放架構決策和進度

## 搭配工具

| 工具 | 用途 |
|------|------|
| [skm](https://github.com/reorx/skm) | 全局 skill 管理 |
| [qmd](https://github.com/tobilu/qmd) | Knowledge search (BM25 + vector) |
| [OpenSpec](https://github.com/openspec-dev/openspec) | Spec-driven development |
