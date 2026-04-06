#!/bin/bash
set -e

# スクリプトのディレクトリを取得
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"

# 依存スクリプトを読み込み
source "$LIB_DIR/cache-manager.sh"
source "$LIB_DIR/git-operations.sh"
source "$LIB_DIR/file-watcher.sh"

# 引数解析
BRANCH_NAME=""
PARENT_BRANCH=""
REFRESH_FLAG=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --from)
      PARENT_BRANCH="$2"
      shift 2
      ;;
    --refresh)
      REFRESH_FLAG=true
      shift
      ;;
    *)
      BRANCH_NAME="$1"
      shift
      ;;
  esac
done

if [ -z "$BRANCH_NAME" ]; then
  echo "エラー: ブランチ名が指定されていません"
  exit 1
fi

# 1. 親ブランチを決定
if [ -z "$PARENT_BRANCH" ]; then
  # 指定がない場合はデフォルトブランチを取得
  PARENT_BRANCH=$(get_default_branch "$REFRESH_FLAG")
fi

echo "親ブランチ: $PARENT_BRANCH"

# 2. Git 操作（checkout, pull）
switch_to_branch "$PARENT_BRANCH"
pull_latest "$PARENT_BRANCH"

# 3. 新ブランチ作成
create_new_branch "$BRANCH_NAME"

# 4. ファイル変更を検出して通知
check_and_notify_file_changes "$PARENT_BRANCH"

# 5. 成功メッセージ
echo ""
echo "✓ ブランチ '$BRANCH_NAME' を '$PARENT_BRANCH' から作成しました"
