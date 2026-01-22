# Neovimでのlean4開発環境セットアップ

## 設定内容

`~/.config/nvim/lua/plugins/lean.lua`に以下の機能を持つLean4設定を追加しました:

### 主な機能

1. **LSPサポート**
   - 自動補完
   - 型情報の表示
   - エラーチェック
   - 定義ジャンプ
   - リファレンス検索

2. **Infoview**
   - Lean4の証明状態を表示する専用ウィンドウ
   - タクティクの適用結果をリアルタイムで確認

3. **Unicode入力**
   - バックスラッシュ(`\`)でUnicode記号を入力可能
   - 例: `\alpha` → `α`, `\to` → `→`, `\forall` → `∀`

4. **構文ハイライト**
   - Tree-sitterによる正確な構文強調表示

5. **進行状況バー**
   - ファイルのコンパイル状態を表示

## セットアップ手順

### 1. Neovimを起動してプラグインをインストール

```bash
nvim
```

起動後、Lazy.nvimが自動的に新しいプラグインをインストールします。
または、以下のコマンドを実行:

```
:Lazy sync
```

### 2. Leanファイルを開く

```bash
nvim Lean4Sample/Basic.lean
```

初回起動時、以下が自動的に実行されます:
- Lean4 LSPサーバーの起動
- Tree-sitterパーサーのインストール
- Infoviewの表示

## 基本的な使い方

### キーマッピング

Leanファイルを開いている時、以下のキーマッピングが利用可能です:

#### 基本操作
- `K` - カーソル位置の型情報を表示
- `gd` - 定義へジャンプ
- `gr` - リファレンスを検索
- `gi` - 実装へジャンプ

#### コード編集
- `<leader>rn` - シンボルをリネーム
- `<leader>ca` - コードアクションを表示
- `<C-k>` - シグネチャヘルプを表示

#### Infoview操作
- Infoviewは.leanファイルを開くと自動的に表示されます
- カーソルを移動すると、その位置の証明状態が表示されます

### Unicode入力

バックスラッシュ(`\`)の後に記号名を入力:

| 入力 | 出力 | 意味 |
|------|------|------|
| `\alpha` | `α` | アルファ |
| `\beta` | `β` | ベータ |
| `\to` | `→` | 矢印（関数の型） |
| `\forall` | `∀` | 全称量化子 |
| `\exists` | `∃` | 存在量化子 |
| `\land` | `∧` | 論理積 |
| `\lor` | `∨` | 論理和 |
| `\neg` | `¬` | 否定 |
| `\ne` | `≠` | 不等号 |
| `\le` | `≤` | 以下 |
| `\ge` | `≥` | 以上 |
| `\times` | `×` | 直積 |
| `\nat` | `ℕ` | 自然数 |
| `\int` | `ℤ` | 整数 |
| `\real` | `ℝ` | 実数 |

完全なリストは`:help lean.nvim-abbreviations`で確認できます。

## トラブルシューティング

### LSPが起動しない

1. Lean4が正しくインストールされているか確認:
   ```bash
   /Users/fujii-yoshitaka/.elan/bin/lean --version
   ```

2. Neovimのログを確認:
   ```
   :LspInfo
   :LspLog
   ```

### Infoviewが表示されない

手動でInfoviewを開く:
```
:LeanInfoviewToggle
```

### プラグインが正しくインストールされていない

Lazy.nvimでプラグインを再インストール:
```
:Lazy clean
:Lazy sync
```

### Tree-sitterのエラー

Tree-sitterパーサーを再インストール:
```
:TSInstall lean
:TSUpdate
```

## おすすめのカラースキーム

Lean4のシンタックスハイライトは、LSPのセマンティックトークンをサポートするカラースキームで最高の表示になります。

`lean.lua`でコメントアウトされている以下のカラースキームがおすすめです:

1. **Catppuccin** (推奨)
   - LSPセマンティックトークンの優れたサポート
   - 柔らかい色合い

2. **TokyoNight**
   - 高いコントラスト
   - モダンな見た目

3. **Gruvbox Material**
   - 目に優しい暖色系
   - 長時間の作業に最適

使用するには、`lean.lua`の対応する部分のコメントを外してください。

## 参考リンク

- [lean.nvim GitHub](https://github.com/Julian/lean.nvim)
- [Lean4公式ドキュメント](https://lean-lang.org/documentation/)
- [LazyVimドキュメント](https://lazyvim.org/)
