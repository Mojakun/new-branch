# New Branch Skill

新しいGitブランチを最新の親ブランチから自動的に作成するClaude Codeカスタムスキル。

## 特徴

- **自動デフォルトブランチ検出**: `main`, `master`, `develop` などを自動検出
- **キャッシュ機能**: 2回目以降は高速にデフォルトブランチを取得
- **対話型ブランチ名生成**: 実装内容を話すだけで適切なブランチ名を提案
- **選択式親ブランチUI**: デフォルトブランチまたはカスタム指定を選択可能
- **親ブランチ指定**: feature ブランチなど任意のブランチから新規作成可能
- **ファイル変更通知**: `package.json` などの重要ファイルの更新を検出して通知
- **プロジェクトごとの設定**: 監視対象ファイルをプロジェクト単位でカスタマイズ可能

## インストール

### 1. リポジトリを配置

このリポジトリを任意のディレクトリにクローンまたは配置します。

```bash
# 例: ホームディレクトリの下に配置
cd ~/Documents
git clone <your-repo-url> new-branch
# または、既存のスキルディレクトリがある場合
cd ~/your-skills-directory
git clone <your-repo-url> new-branch
```

### 2. Claude Code スキルとして登録

シンボリックリンクを作成して、Claude Code がスキルを認識できるようにします：

```bash
# 実際のパスに置き換えてください
ln -s /path/to/new-branch ~/.claude/skills/new-branch

# 例: Documentsに配置した場合
ln -s ~/Documents/new-branch ~/.claude/skills/new-branch

# 例: 専用のスキルディレクトリに配置した場合
ln -s ~/skills/new-branch ~/.claude/skills/new-branch
```

### 3. 依存関係をインストール

`jq`（JSON処理ツール）が必要です。未インストールの場合：

```bash
brew install jq
```

### 4. プロジェクト設定ファイルを作成

監視対象ファイルを設定するため、設定ファイルを作成します：

```bash
cd ~/.claude/skills/new-branch
cp project-config.json.example project-config.json
```

### 5. プロジェクト設定をカスタマイズ

`project-config.json` を編集して、監視したいプロジェクトとファイルを追加します：

```bash
# エディタで開く
code project-config.json  # VS Code の場合
# または
vim project-config.json   # Vim の場合
```

**設定例**：

```json
{
  "/Users/yourname/projects/my-app": {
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
  }
}
```

### 6. 動作確認

プロジェクトディレクトリに移動して、スキルを実行してみます：

```bash
cd /path/to/your/project
# Claude Code で以下を実行
/new-branch
```

成功すれば、対話モードでブランチ名の生成が始まります！

## 使い方

### 対話モード（推奨）

```bash
/new-branch
```

Claude が以下を質問します：

1. **どんな機能や変更を実装しますか？**
   - 回答から適切なブランチ名を自動生成（feature/、refactor/、hotfix/ など）
   - 生成されたブランチ名を確認して変更も可能

2. **親ブランチをどのように決定しますか？**
   - **デフォルトブランチから作成（推奨）**: キャッシュを利用して高速に main/master を取得
   - **親ブランチを指定する**: 既存のブランチ名を入力して、そのブランチから作成

選択式UIで分かりやすく、間違いなくブランチを作成できます。

### 直接指定モード

```bash
# デフォルトブランチから作成
/new-branch feature/add-authentication

# 親ブランチを指定して作成
/new-branch feature/add-authentication --from develop

# キャッシュを更新して作成
/new-branch feature/add-authentication --refresh
```

## プロジェクト設定

`project-config.json` でプロジェクトごとに監視対象ファイルを設定できます：

```json
{
  "/path/to/your/project": {
    "watchFiles": [
      {
        "path": "package.json",
        "message": "⚠️ package.json が更新されています。`npm install` を実行してください。"
      },
      {
        "path": "Gemfile.lock",
        "message": "⚠️ Gemfile.lock が更新されています。`bundle install` を実行してください。"
      }
    ]
  }
}
```

## 仕組み

1. **デフォルトブランチ検出**: 初回実行時に `git symbolic-ref` でデフォルトブランチを検出し、`default-branch-cache.json` に保存
2. **最新版取得**: 親ブランチに切り替えて `git pull` を実行
3. **ブランチ作成**: 新しいブランチを作成
4. **変更検出**: 設定されたファイルが親ブランチから変更されている場合、通知を表示

## キャッシュの手動編集

デフォルトブランチの検出が間違っている場合や、プロジェクトのデフォルトブランチが変更された場合は、`default-branch-cache.json` を直接編集できます：

```json
{
  "/path/to/your/project": "main"
}
```

- **キー**: プロジェクトの絶対パス
- **値**: デフォルトブランチ名

または、`--refresh` フラグで自動再検出することもできます：
```bash
/new-branch feature/new-feature --refresh
```

## ファイル構成

```
new-branch/
├── SKILL.md                          # Claude Codeスキル定義
├── new-branch.sh                     # メインエントリーポイント
├── lib/
│   ├── cache-manager.sh              # キャッシュ管理
│   ├── git-operations.sh             # Git操作
│   └── file-watcher.sh               # ファイル変更検出
├── project-config.json.example       # プロジェクト設定サンプル
├── project-config.json               # プロジェクト設定（gitignore対象）
├── default-branch-cache.json.example # デフォルトブランチキャッシュサンプル
├── default-branch-cache.json         # デフォルトブランチキャッシュ（自動生成、gitignore対象）
├── .gitignore
└── README.md
```

## メリット

- **時間節約**: 手動での親ブランチ切り替え、pull、ブランチ作成が不要
- **命名の一貫性**: Claude が適切な接頭辞（feature/refactor/hotfix）でブランチ名を生成
- **ミス防止**: pullし忘れによるコンフリクトを防ぐ
- **依存関係の通知**: 重要ファイルの変更を自動検出
- **自然な会話フロー**: 何を作るか話すだけでブランチが作成される

## ライセンス

MIT
