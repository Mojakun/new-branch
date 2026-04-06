# New Branch

新しいブランチを最新の親ブランチから作成します。

## Instructions

### Step 1: ブランチ名の決定

引数 `$1` をチェック:
- **引数あり**: そのままブランチ名として使用
- **引数なし**: 対話モードでブランチ名を生成

#### 対話モード（引数なし）の場合

1. ユーザーに質問:
   ```
   どんな機能や変更を実装しますか？
   例: 「ログイン機能を追加」「APIをリファクタリング」「バグ修正」
   ```

2. 回答から作業タイプを判断:
   - 新機能追加 → `feature/`
   - リファクタリング、改善 → `refactor/`
   - バグ修正、緊急対応 → `hotfix/`

3. ブランチ名を生成:
   - 日本語を英語に翻訳
   - kebab-case に変換
   - 接頭辞を付与
   - 例: 「ログイン機能を追加」→ `feature/add-login`

4. 生成したブランチ名を確認:
   ```
   ブランチ名を 'feature/add-login' で作成しますか？
   よろしければ「はい」、変更する場合は新しい名前を入力してください。
   ```

5. ユーザーが別の名前を入力した場合、その名前を使用

#### 親ブランチの決定

引数に `--from <branch>` が含まれているかチェック:
- **含まれている**: 指定されたブランチを親として使用
- **含まれていない**: 対話モードの場合、`AskUserQuestion` で選択肢を表示:

選択肢:
1. **デフォルトブランチから作成（推奨）**
   - 説明: リポジトリのデフォルトブランチ（main/master等）から作成します。キャッシュを利用して高速に取得します。
   - 選択時: スクリプトに `--from` を渡さず、デフォルトブランチを自動取得

2. **親ブランチを指定する**
   - 説明: 既存のブランチを親として指定します。ブランチ名を入力してください。
   - 選択時: 追加の質問でブランチ名を入力してもらい、`--from <入力されたブランチ名>` をスクリプトに渡す

### Step 2: ブランチ作成

1. `new-branch.sh` スクリプトを呼び出し:

   **重要**: ユーザーの現在の作業ディレクトリ（作業中のGitリポジトリ）でスクリプトを実行する必要があります。

   ```bash
   bash ~/.claude/skills/new-branch/new-branch.sh <branch-name> [--from <parent-branch>]
   ```

   注意: `cd` で移動せず、現在のディレクトリのまま実行してください。

2. スクリプトが以下を実行:
   - デフォルトブランチの検出（キャッシュ使用）
   - 最新版のpull
   - 新ブランチの作成
   - ファイル変更チェックと通知

3. 成功メッセージを表示

## Usage

### 対話モード（推奨）
```
/new-branch
```

引数なしで実行すると、Claude が対話形式でブランチ名を提案します。

### 直接指定モード
```
/new-branch <branch-name>
/new-branch <branch-name> --from <parent-branch>
```

例:
```
/new-branch feature/new-feature
/new-branch feature/new-feature --from develop
```

## Configuration Format

スキルリポジトリ内の `project-config.json` で全プロジェクトを一元管理:

```json
{
  "/absolute/path/to/your/project": {
    "watchFiles": [
      {
        "path": "package.json",
        "message": "⚠️ package.json が更新されています。`npm install` を実行してください。"
      },
      {
        "path": "package-lock.json",
        "message": "⚠️ package-lock.json が更新されています。`npm install` を実行してください。"
      }
    ]
  },
  "/absolute/path/to/another/project": {
    "watchFiles": [
      {
        "path": "package.json",
        "message": "⚠️ package.json が更新されています。`yarn install` を実行してください。"
      }
    ]
  }
}
```

- **キー**: プロジェクトの絶対パス
- `watchFiles`: 監視対象ファイルの配列
- `path`: 監視するファイルのパス（プロジェクトルートからの相対パス）
- `message`: 変更検出時に表示するメッセージ
