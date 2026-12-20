# board

A Linear / Raycast-inspired Kanban board built 100% with [Lin](https://github.com/linlang-dev/lin) (`0.19.2+`), [`lin-community/loom`](https://github.com/lin-community/loom) (`.loom` Single-File Components), and [`lin-community/web`](https://github.com/lin-community/web) — compiled to zero-dependency browser JavaScript via `lin build --target js-none`.

一款基于 [Lin](https://github.com/linlang-dev/lin)（`0.19.2+`）、[`lin-community/loom`](https://github.com/lin-community/loom)（`.loom` 单文件组件）与 [`lin-community/web`](https://github.com/lin-community/web) 构建的类 Linear / Raycast 风格现代任务看板，通过 `lin build --target js-none` 编译为零依赖静态前端应用。

**Live Demo / 在线体验**: https://mogud.github.io/board/

![Lin Board Preview](assets/preview.png)

## Highlights

- **Zero-VDOM Fine-Grained Reactivity**: `Signal`, `Computed`, `Batch`, `Context`, and `ForReactive` keyed list reconciliation with `NodeId` & `Scope` reuse.
- **`.loom` Single-File Components**: Modular `<script setup>` + `<template>` components (`TopBar`, `FilterBar`, `KanbanColumn`, `TaskCard`, `TaskDrawer`, `CreateModal`, `CommandPalette`, `BoardApp`).
- **Linear / Raycast UX**:
  - Dark & Light glassmorphism themes persisted in `localStorage`
  - `⌘K` / `Ctrl+K` Command Palette (`Portal` mounted on `document.body`)
  - Slide-over Issue Drawer & Form-validated New Issue Modal (`Field` / `Form`)
  - Real-time search, priority/tag filtering synced with Hash Router, one-click Markdown export (`window.DownloadText`), and clipboard copy
- **Isomorphic Headless Testing**: Full SSR (`RenderToString`) + interactive lifecycle + zero-leak verification under native `lin test`.

## Local Development

```bash
# Build .loom SFCs + dist/board.mjs + dist/lin-web.mjs
node scripts/build.mjs

# Run native headless tests (zero-leak assertions)
lin check --deny-warnings
lin test --no-cache

# Serve locally (any static server, or Loom's dev server)
node .lin/deps/loom/scripts/dev-server.mjs --root . --entry . --out dist/board.mjs --port 5173
```

## License

[Apache-2.0](LICENSE)
