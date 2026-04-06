#!/bin/bash

CACHE_FILE="$SCRIPT_DIR/default-branch-cache.json"

# キャッシュファイルを初期化
init_cache() {
  [ ! -f "$CACHE_FILE" ] && echo "{}" > "$CACHE_FILE"
}

# デフォルトブランチを取得（キャッシュから、またはGitから検出）
get_default_branch() {
  local refresh_flag="${1:-false}"
  local repo_path=$(git rev-parse --show-toplevel 2>/dev/null)

  if [ -z "$repo_path" ]; then
    echo "エラー: Gitリポジトリではありません" >&2
    exit 1
  fi

  init_cache

  # キャッシュから読み取り（--refresh 指定時はスキップ）
  if [ "$refresh_flag" = false ]; then
    local cached_branch=$(jq -r --arg repo "$repo_path" '.[$repo] // empty' "$CACHE_FILE" 2>/dev/null)

    if [ -n "$cached_branch" ]; then
      echo "$cached_branch"
      return
    fi
  fi

  # キャッシュにない場合は検出
  local default_branch=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@')

  # フォールバック
  if [ -z "$default_branch" ]; then
    for branch in main master develop; do
      if git show-ref --verify --quiet refs/remotes/origin/$branch; then
        default_branch=$branch
        break
      fi
    done
  fi

  if [ -z "$default_branch" ]; then
    echo "エラー: デフォルトブランチを検出できませんでした" >&2
    exit 1
  fi

  # キャッシュに保存
  jq --arg repo "$repo_path" --arg branch "$default_branch" \
    '.[$repo] = $branch' "$CACHE_FILE" > "$CACHE_FILE.tmp"
  mv "$CACHE_FILE.tmp" "$CACHE_FILE"

  echo "$default_branch"
}
