# lean4-sample

Lean4を学ぶためのサンプルプロジェクトです。

## 必要な環境

- [Lean4](https://lean-lang.org/) (このプロジェクトではv4.15.0を使用)
- [elan](https://github.com/leanprover/elan) (Lean4のバージョンマネージャー)

## セットアップ

```bash
# 依存関係をビルド
lake build
```

## プロジェクト構成

```
.
├── lakefile.lean          # Lakeビルド設定
├── lean-toolchain         # 使用するLean4のバージョン
├── Main.lean              # メインエントリーポイント
├── Lean4Sample.lean       # ライブラリルート
└── Lean4Sample/
    ├── Basic.lean         # 基本的な型と関数
    └── Proofs.lean        # 定理証明の基礎
```

## 学習の進め方

### 1. 基本編 (`Lean4Sample/Basic.lean`)

このファイルでは以下の基本的な概念を学べます:

- **基本的な型**: Nat, Int, String, Bool
- **関数定義**: 単純な関数、型推論
- **カスタム型**: inductiveを使った型定義
- **パターンマッチング**: match式の使い方
- **再帰関数**: 階乗、リストの合計
- **Option型**: 安全な除算
- **構造体**: Pointの定義と使用

```bash
# ファイルを開いて#evalコマンドを実行してみましょう
```

### 2. 証明編 (`Lean4Sample/Proofs.lean`)

このファイルでは以下の定理証明の基礎を学べます:

- **基本的な証明**: 等式の性質
- **自然数に関する証明**: 加法の性質
- **論理的な命題**: 含意、連言、選言
- **帰納的な証明**: リストの性質
- **カスタム型の証明**: Even型の性質
- **タクティク**: rfl, intro, apply, rewrite, simp, cases

### 3. プロジェクトの実行

```bash
# プログラムを実行
lake exe lean4-sample
```

## 主要なタクティク

- `rfl`: 反射律 (x = x)
- `intro`: 仮定を導入
- `apply`: 関数や定理を適用
- `exact`: 直接証明を与える
- `rw` / `rewrite`: 等式で書き換え
- `simp`: 簡約化
- `cases`: 場合分け
- `induction`: 帰納法
- `by_contra`: 背理法

## さらに学ぶために

- [Lean4公式ドキュメント](https://lean-lang.org/documentation/)
- [Theorem Proving in Lean 4](https://leanprover.github.io/theorem_proving_in_lean4/)
- [Functional Programming in Lean](https://leanprover.github.io/functional_programming_in_lean/)

## エディタのセットアップ

### VS Code
[Lean4拡張機能](https://marketplace.visualstudio.com/items?itemName=leanprover.lean4)をインストールすると、リアルタイムで型情報や証明の状態を確認できます。

### Neovim
Neovimでの開発環境セットアップについては、[NEOVIM_SETUP.md](./NEOVIM_SETUP.md)を参照してください。

## Tips

1. `#eval`コマンドで式を評価できます
2. `#check`コマンドで型を確認できます
3. `#print`コマンドで定義を表示できます
4. Unicode記号を使うことで、数学的な表記が可能です（`→`, `∀`, `∃`, `∧`, `∨`など）
