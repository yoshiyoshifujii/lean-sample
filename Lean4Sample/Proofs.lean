/-!
# Lean4での定理証明

このファイルではLean4の定理証明の基礎を学びます。
-/

/- ## 1. 基本的な証明 -/

-- 恒等律: x = x
theorem my_id_eq (x : Nat) : x = x := rfl

-- 対称律: x = y ならば y = x
theorem my_sym_eq (x y : Nat) (h : x = y) : y = x := h.symm

-- 推移律: x = y かつ y = z ならば x = z
theorem my_trans_eq (x y z : Nat) (h1 : x = y) (h2 : y = z) : x = z :=
  h1.trans h2


/- ## 2. 自然数に関する証明 -/

-- 0 + n = n (定義により成り立つ)
-- Lean4では0 + nは定義上nと等しいので、rflで証明できます
#check (Nat.zero_add : ∀ n, 0 + n = n)

-- n + 0 = n (再帰的な構造を使った証明)
theorem my_add_zero (n : Nat) : n + 0 = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [Nat.add_succ, ih]

-- 加法の結合律の例
theorem my_add_assoc (a b c : Nat) : (a + b) + c = a + (b + c) := by
  induction c with
  | zero =>
    rw [Nat.add_zero, Nat.add_zero]
  | succ c ih =>
    rw [Nat.add_succ, Nat.add_succ, Nat.add_succ, ih]


/- ## 3. 論理的な命題の証明 -/

-- 含意: P → P
theorem impl_self (P : Prop) : P → P := fun h => h

-- モーダスポネンス: P かつ (P → Q) ならば Q
theorem modus_ponens (P Q : Prop) (hp : P) (hpq : P → Q) : Q :=
  hpq hp

-- 連言の交換律: P ∧ Q → Q ∧ P
theorem my_and_comm (P Q : Prop) : P ∧ Q → Q ∧ P := by
  intro h
  exact ⟨h.right, h.left⟩

-- 選言の交換律: P ∨ Q → Q ∨ P
theorem my_or_comm (P Q : Prop) : P ∨ Q → Q ∨ P := by
  intro h
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq


/- ## 4. リストに関する証明 -/

-- 空リストの長さは0
theorem length_nil : List.length ([] : List α) = 0 := rfl

-- リストの反転を2回適用すると元に戻る
theorem reverse_reverse (xs : List α) : xs.reverse.reverse = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp [List.reverse_cons, ih]


/- ## 5. カスタム型の性質の証明 -/

-- Even型: 偶数を表す型
inductive Even : Nat → Prop where
  | zero : Even 0
  | succ_succ : ∀ n, Even n → Even (n + 2)

-- 0は偶数
example : Even 0 := Even.zero

-- 2は偶数
example : Even 2 := Even.succ_succ 0 Even.zero

-- 4は偶数
example : Even 4 := Even.succ_succ 2 (Even.succ_succ 0 Even.zero)

-- 偶数の和は偶数
theorem even_add (m n : Nat) (hm : Even m) (hn : Even n) : Even (m + n) := by
  induction hm with
  | zero =>
    -- 0 + n = n なので、Even n を示せばよい
    rw [Nat.zero_add]
    exact hn
  | succ_succ m' hm' ih =>
    -- (m' + 2) + n = m' + n + 2 を示す
    -- まず (m' + 2) + n を展開
    show Even ((m' + 2) + n)
    -- これは m' + (2 + n) と等しい
    rw [Nat.add_assoc]
    -- 2 + n = n + 2 なので
    rw [Nat.add_comm 2 n]
    -- m' + (n + 2) となる
    rw [← Nat.add_assoc]
    -- (m' + n) + 2 なので、Even.succ_succを適用できる
    exact Even.succ_succ _ ih


/- ## 6. タクティクの使用例 -/

-- rfl: 反射律
example (x : Nat) : x = x := rfl

-- intro: 仮定を導入
example (P Q : Prop) : P → Q → P := by
  intro hp
  intro hq
  exact hp

-- apply: 関数や定理を適用
example (P Q R : Prop) (hpq : P → Q) (hqr : Q → R) (hp : P) : R := by
  apply hqr
  apply hpq
  exact hp

-- rewrite (rw): 等式を使って書き換え
example (x y z : Nat) (h1 : x = y) (h2 : y = z) : x = z := by
  rw [h1]
  exact h2

-- simp: 簡約化
example (x : Nat) : x + 0 = x := by simp

-- cases: 場合分け
example (P Q : Prop) (h : P ∨ Q) : Q ∨ P := by
  cases h with
  | inl hp => exact Or.inr hp
  | inr hq => exact Or.inl hq


/- ## 7. 練習問題 -/

-- 練習1: 加法の可換律を証明してみましょう
theorem my_add_comm (a b : Nat) : a + b = b + a := by
  induction b with
  | zero =>
    rw [Nat.add_zero, Nat.zero_add]
  | succ b ih =>
    rw [Nat.add_succ, Nat.succ_add]
    rw [ih]

-- 練習2: 連言の結合律を証明してみましょう
theorem my_and_assoc (P Q R : Prop) : (P ∧ Q) ∧ R ↔ P ∧ (Q ∧ R) := by
  apply Iff.intro
  · intro h
    exact ⟨h.left.left, h.left.right, h.right⟩
  · intro h
    exact ⟨⟨h.left, h.right.left⟩, h.right.right⟩

-- 練習3: 二重否定除去(古典論理)
open Classical
theorem double_neg (P : Prop) : ¬¬P → P := by
  intro h
  -- by_contraはClassical.byContradictionを使う
  apply Classical.byContradiction
  intro hnp
  exact h hnp
