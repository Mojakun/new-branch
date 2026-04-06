#!/bin/bash

PROJECT_CONFIG="$SCRIPT_DIR/project-config.json"

# ファイル変更をチェックして通知
check_and_notify_file_changes() {
  local parent_branch="$1"
  local repo_path=$(git rev-parse --show-toplevel 2>/dev/null)

  if [ ! -f "$PROJECT_CONFIG" ]; then
    return
  fi

  # 現在のプロジェクトの設定を取得
  local project_settings=$(jq -r --arg repo "$repo_path" '.[$repo] // empty' "$PROJECT_CONFIG")

  if [ -z "$project_settings" ] || [ "$project_settings" = "null" ]; then
    return
  fi

  # 監視対象ファイルを取得
  local watch_files=$(echo "$project_settings" | jq -r '.watchFiles[]? | @json')

  if [ -z "$watch_files" ]; then
    return
  fi

  echo "$watch_files" | while IFS= read -r file_config; do
    local file_path=$(echo "$file_config" | jq -r '.path')
    local message=$(echo "$file_config" | jq -r '.message')

    if [ -f "$file_path" ]; then
      # 親ブランチとの差分をチェック
      if git diff "$parent_branch" HEAD -- "$file_path" 2>/dev/null | grep -q .; then
        echo ""
        echo "$message"
      fi
    fi
  done
}
