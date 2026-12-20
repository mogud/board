set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-Command"]

ext := if os() == "windows" { ".exe" } else { "" }
lin_home := env("LIN_HOME", home_directory() / ".lin")
shim_lin := lin_home / "bin" / ("lin" + ext)
lin := env("LIN_BIN", if path_exists(shim_lin) == "true" { shim_lin } else { "lin" })

default:
    @just --list

# 编译 .loom 单文件组件、打包 dist/board.mjs 与 dist/lin-web.mjs
build:
    node scripts/build.mjs

# 静态预览服务器（默认 http://127.0.0.1:5173）
preview port="5173": build
    node .lin/deps/loom/scripts/dev-server.mjs --root . --entry . --port {{port}} --no-watch

# 开发监听模式（改 .loom / .lin / .css 自动重编与热刷新）
dev port="5173": build
    node .lin/deps/loom/scripts/dev-server.mjs --root . --entry . --out dist/board.mjs --port {{port}}

# 代码格式化
fmt:
    {{lin}} fmt -w src

# 格式与类型检查
check:
    {{lin}} fmt --check src
    {{lin}} check --deny-warnings

# 运行 Native 无头单测
test *args:
    {{lin}} test --no-cache {{args}}

# 完整校验
verify: check test build
