# Lin Board

A static Kanban app written in [Lin](https://github.com/linlang-dev/lin) and [Loom](https://github.com/lin-community/loom) single-file components. Lin compiles the app to browser JavaScript. [Web](https://github.com/lin-community/web) supplies the generic loader and DOM bridge. The page contains no handwritten application JavaScript.

任务看板的交互、持久化、开发者面板、构建脚本和浏览器测试都由 Lin 实现。使用 **Lin 0.22.0-beta.3** 与官方包依赖构建，支持直接访问[线上演示](https://mogud.github.io/board/)。

![Lin Board](assets/preview.png)

## 本地运行

进入 `board/`，使用 Lin 0.22.0-beta.3 和 Node.js 执行以下命令（首次运行会自动拉取 `lin-community/loom` 与 `lin-community/web` 依赖）。

```sh
lin version
lin run scripts/build.lin
node .lin/vendor/loom/scripts/dev-server.mjs --root dist --static --port 5173
```

在浏览器打开 [127.0.0.1:5173](http://127.0.0.1:5173/)。也可以执行 `just preview`。开发时运行 `just dev`。可用环境变量 `LIN_BIN` 指定 0.22.0-beta.3 的可执行文件。

[构建工具](scripts/build.lin) 调用 Loom 的 `loomc` 把 `src/*.loom` 编译为同名 `.lin`，再通过 Lin 生成完整的 `dist/`。修改组件时请编辑 `.loom` 源文件。Node.js 用于运行 Loom 的组件编译器和开发服务器。浏览器执行 Lin 编译出的 `board.mjs` 和 Web 提供的通用加载器 `lin-mount.mjs`、DOM 桥接 `lin-web.mjs`。

界面使用本地 Inter Variable，中文由系统字体补充。任务编号和计数器使用等宽数字，Inspector 源码使用等宽字体。字体和许可随站点一起构建，无需访问外部字体服务。

## 一分钟验收

1. 用新浏览器配置打开看板，点击 **Inspect → Zero counters**。把 In Review 中的 LIN-104 拖到 LIN-103 上方。预览线表示松手后的插入位置。初始 8 张卡片都应复用，移动 1 个根节点，创建和移除均为 0。
2. 将 LIN-103 拖到 Done 中间，进度从 2/8 变成 3/8。刷新后检查顺序和进度。每列是独立的 keyed 列表，跨列时对应卡片会从原列表移除并在新列表挂载。
3. 选择 Urgent，把卡片拖进空列，清除筛选后检查隐藏任务仍在。拖动时按 Esc 或在列外松手可取消。
4. 打开 **Inspect → Source**。操作筛选栏、卡片或弹窗，查看对应的 `.loom` 源码。手动选择文件会暂停跟随，勾选 **Follow interactions** 可以恢复。
5. 在新建任务窗口输入草稿，按 Ctrl+K 或 ⌘K，再按 Esc。命令面板关闭后，草稿和输入焦点应保留。

触摸屏从卡片左上角的六点手柄开始拖动，其他区域可以滚动。键盘聚焦卡片标题后，Alt+↑/↓ 在列内排序，Alt+←/→ 跨列移动。左右按钮仍可用。移动动画遵循浏览器的减少动态效果设置。

任务和主题保存在当前站点的 localStorage。优先级同步到地址栏的 hash。搜索、标签筛选、表单校验、剪贴板和 Markdown 导出都在本地运行。**Reset 会用示例数据覆盖当前看板。**

## 面板数字怎么读

| 分组 | 统计范围 |
| --- | --- |
| Keyed DOM | Loom 所有带 key 列表的根节点，包括命令结果。Created、Reused、Removed 分别累计挂载、保留和移除的根节点数。Moved 统计实际的 `insertBefore` 移动，是复用的一部分。 |
| Reactivity | Signal writes 包含 `Set` 和 `Update`，Effect runs 包含首次执行。面板在本轮响应式更新结束后读取计数。 |
| Active | Web 当前持有的 Node ID 数（含文本与注释）、活动 Effect、Scope 和 DOM 监听器。包含面板自身以及拖动期间的临时资源。 |

**Zero counters** 只重置累计值的显示基线。**Source** 来自 `@Embed("*.loom")`，展示这次构建实际使用的组件源码。

## 验证

```sh
lin run scripts/build.lin
lin fmt --check src scripts
lin check scripts/build.lin --deny-warnings
lin check --deny-warnings
lin test --no-cache
```

以上命令也可通过 `just verify` 运行。

### 浏览器回归

[端到端测试](scripts/e2e/src/main.lin) 是独立的原生 Lin 包，直接通过 Chrome DevTools Protocol 发送鼠标、键盘和触控事件，读取 DOM、字体和焦点。它会在随机回环端口提供刚构建的 `dist/`，使用临时浏览器配置，不会读写日常浏览器或 5173 预览里的看板数据。

仅运行这组测试时需要本机 Chromium（测试包通过官方包依赖 `lin-community/ws`）。可用环境变量 `CHROME` 指定浏览器可执行文件，无需安装 Playwright 或 ChromeDriver。

```sh
just e2e
```

也可在构建后直接执行 `lin run scripts/e2e`。测试覆盖卡片排序、持久化、弹窗焦点、Inspector、源码逐文件比对、触控滚动、减少动态效果和窄屏布局。

## License

[Apache-2.0](LICENSE)

The bundled Inter Variable font comes from [inter-ui 4.1.0](https://www.npmjs.com/package/inter-ui/v/4.1.0) and uses the [SIL Open Font License 1.1](assets/fonts/Inter-LICENSE.txt).
