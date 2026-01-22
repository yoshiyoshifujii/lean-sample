/-!
# Lean4の基礎

このファイルではLean4の基本的な概念を学びます。
-/

/- ## 1. 基本的な型 -/

-- 自然数
def myNat : Nat := 42

-- 整数
def myInt : Int := -5

-- 文字列
def myString : String := "Hello, Lean4!"

-- ブール値
def myBool : Bool := true


/- ## 2. 関数定義 -/

-- 単純な関数
def add (x y : Nat) : Nat :=
  x + y

-- 複数行の関数
def multiply (x y : Nat) : Nat :=
  x * y

-- 関数の使用例
#eval add 3 5        -- 8
#eval multiply 4 6   -- 24


/- ## 3. 型の推論 -/

-- Lean4は型を推論できます
def addInferred (x y : Nat) := x + y

#eval addInferred 10 20  -- 30


/- ## 4. パターンマッチング -/

-- カスタム型の定義
inductive Color where
  | red
  | green
  | blue
  deriving Repr

-- パターンマッチングを使った関数
def colorToString (c : Color) : String :=
  match c with
  | Color.red => "赤"
  | Color.green => "緑"
  | Color.blue => "青"

#eval colorToString Color.red    -- "赤"
#eval colorToString Color.green  -- "緑"


/- ## 5. リスト -/

-- リストの定義
def myList : List Nat := [1, 2, 3, 4, 5]

-- リストの長さ
#eval myList.length  -- 5

-- リストの先頭要素
#eval myList.head?   -- some 1


/- ## 6. 再帰関数 -/

-- 階乗を計算する関数
def factorial (n : Nat) : Nat :=
  match n with
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5  -- 120

-- リストの合計を計算する関数
def sumList (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: xs => x + sumList xs

#eval sumList [1, 2, 3, 4, 5]  -- 15


/- ## 7. Option型 -/

-- Option型は値が存在するかどうかを表現します
def safeDivide (x y : Nat) : Option Nat :=
  if y == 0 then
    none
  else
    some (x / y)

#eval safeDivide 10 2  -- some 5
#eval safeDivide 10 0  -- none


/- ## 8. 構造体 -/

structure Point where
  x : Float
  y : Float
  deriving Repr

-- 構造体のインスタンス作成
def myPoint : Point := { x := 3.0, y := 4.0 }

-- 構造体のフィールドアクセス
#eval myPoint.x  -- 3.0
#eval myPoint.y  -- 4.0

-- 2点間の距離を計算する関数
def distance (p1 p2 : Point) : Float :=
  let dx := p1.x - p2.x
  let dy := p1.y - p2.y
  Float.sqrt (dx * dx + dy * dy)

def origin : Point := { x := 0.0, y := 0.0 }
#eval distance origin myPoint  -- 5.0
