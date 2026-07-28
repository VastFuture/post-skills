#!/bin/bash
# 快速测试脚本

echo "=== 微信公众号草稿发布工具 - 测试 ==="
echo ""

# 检查配置（支持项目级和用户级配置）
VIBE_PROJECT=".vibe-writer/accounts"
VIBE_USER="$HOME/.vibe-writer/config/accounts"

# 查找可用配置
if [ -d "$VIBE_PROJECT" ]; then
    # 查找项目级配置
    for dir in "$VIBE_PROJECT"/*/; do
        if [ -f "$dir/config.json" ]; then
            CONFIG_FILE="$dir/config.json"
            break
        fi
    done
fi

# 回退到用户级配置
if [ -z "$CONFIG_FILE" ] && [ -d "$VIBE_USER" ]; then
    for dir in "$VIBE_USER"/*/; do
        if [ -f "$dir/config.json" ]; then
            CONFIG_FILE="$dir/config.json"
            break
        fi
    done
fi

if [ -z "$CONFIG_FILE" ]; then
    echo "❌ 配置文件不存在"
    echo "请配置公众号凭证："
    echo "  项目级：mkdir -p .vibe-writer/accounts/你的公众号名"
    echo "        写入 config.json（包含 appid 和 appsecret）"
    echo "  用户级：mkdir -p ~/.vibe-writer/config/accounts/你的公众号名"
    echo "        写入 config.json"
    exit 1
fi

echo "✓ 配置文件存在"
echo ""

# 测试发布示例文章
echo "→ 正在测试发布示例文章..."
echo ""

python3 publisher.py \
    --title "测试文章 - $(date '+%Y-%m-%d %H:%M:%S')" \
    --content example.html \
    --author "测试作者" \
    --digest "这是一篇测试文章"

echo ""
echo "测试完成！请前往公众号后台查看草稿"
