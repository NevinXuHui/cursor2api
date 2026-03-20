#!/bin/bash
set -e

MODE="${1:-prod}"

echo "========================================"
echo "  Cursor2API - 本地启动脚本"
echo "  模式: $MODE"
echo "========================================"

# 检查 Node.js
if ! command -v node >/dev/null 2>&1; then
    echo "[错误] 未找到 Node.js，请先安装 Node.js v20+"
    exit 1
fi

# 检查依赖
if [ ! -d "node_modules" ]; then
    echo "[依赖] 正在安装依赖..."
    npm install
fi

# 检查配置文件
if [ ! -f "config.yaml" ]; then
    echo "[配置] 未找到 config.yaml，从模板复制..."
    cp config.yaml.example config.yaml
    echo "[配置] 已生成 config.yaml，请按需修改后重新运行"
fi

case "$MODE" in
    dev)
        echo "[启动] 开发模式（热重载）..."
        npm run dev
        ;;
    prod)
        echo "[构建] 编译 TypeScript..."
        npm run build
        echo "[启动] 生产模式..."
        NODE_ENV=production npm start
        ;;
    build)
        echo "[构建] 仅编译 TypeScript..."
        npm run build
        echo "[完成] 产物在 dist/ 目录"
        ;;
    test)
        echo "[测试] 运行全部单元测试..."
        npm run test:all
        ;;
    *)
        echo "用法: $0 [dev|prod|build|test]"
        echo "  dev   - 开发模式，热重载（默认）"
        echo "  prod  - 生产模式，先编译再启动"
        echo "  build - 仅编译 TypeScript"
        echo "  test  - 运行全部单元测试"
        exit 1
        ;;
esac
