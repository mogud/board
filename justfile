set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-Command"]

ext := if os() == "windows" { ".exe" } else { "" }
lin_home := env("LIN_HOME", home_directory() / ".lin")
local_lin := lin_home / "toolchains" / "0.22.0-beta.3" / "bin" / ("lin" + ext)
lin := env("LIN_BIN", if path_exists(local_lin) == "true" { local_lin } else { "lin" })
run_lin := if os() == "windows" { '& "' + lin + '"' } else { quote(lin) }

default:
    @just --list

# 编译 .loom 单文件组件，在 dist 生成完整静态站点
build:
    {{run_lin}} run scripts/build.lin

# 静态预览服务器（默认 http://127.0.0.1:5173）
preview port="5173": build
    node .lin/vendor/loom/scripts/dev-server.mjs --root dist --port {{port}} --static

# 开发监听模式（改 .loom / .lin / .css 自动重编与热刷新）
dev port="5173": build
    node .lin/vendor/loom/scripts/dev-server.mjs --root . --entry . --web-bridge .lin/vendor/web/bridge/lin-web.mjs --lin "{{lin}}" --out dist/board.mjs --port {{port}}

# 代码格式化
fmt:
    {{run_lin}} fmt -w src scripts

# 格式与类型检查
check:
    {{run_lin}} fmt --check src scripts
    {{run_lin}} check scripts/build.lin --deny-warnings
    {{run_lin}} check --deny-warnings

# 运行 Native 无头单测
test *args:
    {{run_lin}} test --no-cache {{args}}

# 完整校验
verify: build check test

# Lin 通过 DevTools 协议直接驱动本地 Chromium
e2e: build
    {{run_lin}} check scripts/e2e --deny-warnings
    {{run_lin}} run scripts/e2e
