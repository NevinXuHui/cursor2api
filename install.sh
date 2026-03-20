#!/usr/bin/env bash
# install.sh — 编译并以 systemd 服务方式在当前目录运行 cursor2api
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SERVICE_NAME="cursor2api"
NODE_BIN="$(command -v node)"
PORT="${PORT:-3010}"

# ──────────────────────────────────────────────
# 权限检查
# ──────────────────────────────────────────────
if [[ $EUID -ne 0 ]]; then
  echo "错误: 请以 root 或 sudo 运行此脚本" >&2
  exit 1
fi

# ──────────────────────────────────────────────
# 依赖检查
# ──────────────────────────────────────────────
for cmd in node npm; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "错误: 未找到命令 '$cmd'，请先安装 Node.js" >&2
    exit 1
  fi
done

echo "[1/3] 检测到 Node.js $(node --version)"

# ──────────────────────────────────────────────
# 安装依赖 + 编译
# ──────────────────────────────────────────────
cd "$SCRIPT_DIR"

echo "[2/3] 安装依赖并编译..."
npm ci
npm run build

# ──────────────────────────────────────────────
# 写入 systemd 单元文件（WorkingDirectory = 当前目录）
# ──────────────────────────────────────────────
echo "[3/3] 配置 systemd 服务..."

UNIT_FILE="/etc/systemd/system/${SERVICE_NAME}.service"
RUN_USER="${SUDO_USER:-$(whoami)}"

cat > "$UNIT_FILE" << EOF
[Unit]
Description=cursor2api — Cursor AI proxy for Claude Code
After=network.target

[Service]
Type=simple
User=${RUN_USER}
WorkingDirectory=${SCRIPT_DIR}
ExecStart=${NODE_BIN} ${SCRIPT_DIR}/dist/index.js
Restart=on-failure
RestartSec=5s
StandardOutput=journal
StandardError=journal
SyslogIdentifier=${SERVICE_NAME}
EnvironmentFile=-${SCRIPT_DIR}/.env

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable --now "$SERVICE_NAME"

echo ""
echo "====================================="
echo " cursor2api 部署完成"
echo "====================================="
echo " 目录:      $SCRIPT_DIR"
echo " 运行用户:  $RUN_USER"
echo " 服务状态:  systemctl status $SERVICE_NAME"
echo " 查看日志:  journalctl -u $SERVICE_NAME -f"
echo "====================================="
