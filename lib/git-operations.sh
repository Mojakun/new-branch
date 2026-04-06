#!/bin/bash

# 指定されたブランチに切り替え
switch_to_branch() {
  local branch="$1"
  echo "ブランチ '$branch' に切り替えています..."
  git checkout "$branch"
}

# 最新版をpull
pull_latest() {
  local branch="$1"
  echo "最新版を取得しています..."
  git pull origin "$branch"
}

# 新しいブランチを作成
create_new_branch() {
  local branch_name="$1"
  echo "新しいブランチ '$branch_name' を作成しています..."
  git checkout -b "$branch_name"
}
