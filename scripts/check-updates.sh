#!/bin/bash
#==============================================================================
# Temporal Docs 中文翻译同步检查脚本
#
# 用法:
#   bash scripts/check-updates.sh                    # 对比 upstream/main
#   bash scripts/check-updates.sh upstream main     # 指定 remote 和分支
#   LOCAL_MODE=1 bash scripts/check-updates.sh      # 本地模式（无网络）
#
# 前置条件:
#   git remote add upstream https://github.com/temporalio/documentation.git
#   git fetch upstream
#
# 输出:
#   - [N] 新增文件（英文有，中文无）
#   - [M] 修改文件（英文有更新，中文需同步）
#   - [=] 无变更文件
#==============================================================================

set -e

UPSTREAM="${1:-upstream}"
UPSTREAM_BRANCH="${2:-main}"
LOCALE_DIR="i18n/zh-CN/docusaurus-plugin-content-docs/current"
SOURCE_DIR="docs"

echo "=========================================="
echo "Temporal Docs 中文同步检查"
echo "  upstream: $UPSTREAM/$UPSTREAM_BRANCH"
echo "=========================================="
echo ""

# 检查 upstream 是否存在
if ! git remote get-url "$UPSTREAM" &>/dev/null; then
    echo "[ERROR] Remote '$UPSTREAM' not found."
    echo "  请先配置 upstream:"
    echo "  git remote add upstream https://github.com/temporalio/documentation.git"
    echo "  git fetch upstream"
    echo ""
    echo "  或使用本地模式（无需网络）:"
    echo "  LOCAL_MODE=1 bash scripts/check-updates.sh"
    exit 1
fi

# 检查 upstream 分支是否存在，不存在则尝试 fetch
if ! git rev-parse "$UPSTREAM/$UPSTREAM_BRANCH" &>/dev/null; then
    echo "[INFO] 分支 $UPSTREAM/$UPSTREAM_BRANCH 不存在，尝试 fetch..."
    if timeout 20 git fetch "$UPSTREAM" "$UPSTREAM_BRANCH" --depth=1 2>/dev/null; then
        echo "[OK] fetch 成功"
    else
        echo "[ERROR] fetch 失败，请检查网络"
        echo ""
        echo "使用本地模式（无需网络）:"
        echo "  LOCAL_MODE=1 bash scripts/check-updates.sh"
        exit 1
    fi
fi

# 获取变更文件列表 (相对于 docs/)
# 排除嵌套目录中的重复统计，只取 docs/ 直接子目录下的 md/mdx
CHANGED=$(git diff --name-only "$UPSTREAM/$UPSTREAM_BRANCH" HEAD -- 'docs/*.md' 'docs/*.mdx' 'docs/**/*.md' 'docs/**/*.mdx' 2>/dev/null || echo "")

if [ -z "$CHANGED" ]; then
    echo "  未检测到英文文档变更，文档已是最新。"
    echo ""
    exit 0
fi

echo "=== 英文文档变更 ==="
echo ""

TOTAL=0
NEW_COUNT=0
MOD_COUNT=0
OK_COUNT=0

echo "$CHANGED" | while read -r file; do
    # 跳过 nested 目录的 .mdx 索引文件（会在父级 .mdx 中处理）
    if echo "$file" | grep -q 'index\.mdx$'; then
        zh_path="$LOCALE_DIR/${file#docs/}"
        if [ -f "$zh_path" ]; then
            printf "  [=] %-60s (已有中文)\n" "$file"
        fi
        continue
    fi

    zh_path="$LOCALE_DIR/${file#docs/}"
    TOTAL=$((TOTAL + 1))

    if [ ! -f "$zh_path" ]; then
        echo "  [N] $file  →  $zh_path (缺少中文)"
        NEW_COUNT=$((NEW_COUNT + 1))
    else
        # 比对文件内容是否有实质性变更（排除只是时间戳/编辑链接等自动生成的差异）
        if diff -q "$file" "$zh_path" &>/dev/null; then
            printf "  [=] %-60s (已是最新)\n" "$file"
            OK_COUNT=$((OK_COUNT + 1))
        else
            echo "  [M] $file  →  $zh_path (英文有更新，需同步中文)"
            MOD_COUNT=$((MOD_COUNT + 1))
        fi
    fi
done

echo ""
echo "=== 汇总 ==="
echo "  upstream: $UPSTREAM/$UPSTREAM_BRANCH"
echo "  变更文件总数: $TOTAL"
echo "  新增翻译: $NEW_COUNT | 需同步: $MOD_COUNT | 已是最新: $OK_COUNT"
echo ""
echo "=== 下一步 ==="
echo "  1. 查看变更详情: git diff $UPSTREAM/$UPSTREAM_BRANCH -- docs/"
echo "  2. 翻译新增文件: cp docs/X i18n/zh-CN/docusaurus-plugin-content-docs/current/X"
echo "  3. 构建验证:    yarn build --locale zh-CN"
echo "  4. 本地预览:    yarn start --locale zh-CN --port 3001"
echo "=========================================="
