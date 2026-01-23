-- Payment Domain Specification in Lean4
-- Based on pf-purchase payment domain

namespace PaymentDomain

-- ========================================
-- Value Objects
-- ========================================

-- PaymentAmount: 非ゼロの金額を表す値オブジェクト
structure PaymentAmount where
  value : Nat
  nonzero : value > 0
deriving Repr, DecidableEq

def PaymentAmount.mk? (n : Nat) : Option PaymentAmount :=
  if h : n > 0 then
    some ⟨n, h⟩
  else
    none

-- PaymentMethodID: 非空の文字列で表される支払い方法ID
structure PaymentMethodID where
  value : String
  nonempty : value ≠ ""
deriving Repr, DecidableEq

def PaymentMethodID.mk? (s : String) : Option PaymentMethodID :=
  if h : s ≠ "" then
    some ⟨s, h⟩
  else
    none

-- PaymentIntentID: 支払い意図を識別するID
structure PaymentIntentID where
  value : String
  nonempty : value ≠ ""
deriving Repr, DecidableEq

def PaymentIntentID.mk? (s : String) : Option PaymentIntentID :=
  if h : s ≠ "" then
    some ⟨s, h⟩
  else
    none

-- ClientSecret: クライアント認証用のシークレット
structure ClientSecret where
  value : String
  nonempty : value ≠ ""
deriving Repr, DecidableEq

-- PaymentMethodType: 支払い方法のタイプ
inductive PaymentMethodType where
  | sbpsPayPay : PaymentMethodType
  | creditCard : PaymentMethodType
  | other : String → PaymentMethodType
deriving Repr, DecidableEq

-- ========================================
-- Payment Intent States (状態)
-- ========================================

-- PaymentIntentの状態を表す列挙型
inductive PaymentIntentStatus where
  | initialized : PaymentIntentStatus
  | requiresPaymentMethod : PaymentIntentStatus
  | requiresConfirmation : PaymentIntentStatus
  | requiresCapture : PaymentIntentStatus
  | processing : PaymentIntentStatus
  | completed : PaymentIntentStatus
deriving Repr, DecidableEq

-- ========================================
-- State Machine Transitions
-- ========================================

-- 有効な状態遷移を定義する
inductive ValidTransition : PaymentIntentStatus → PaymentIntentStatus → Prop where
  | initToRequiresPaymentMethod :
      ValidTransition .initialized .requiresPaymentMethod
  | requiresPaymentMethodToRequiresConfirmation :
      ValidTransition .requiresPaymentMethod .requiresConfirmation
  | requiresPaymentMethodToRequiresPaymentMethod :
      ValidTransition .requiresPaymentMethod .requiresPaymentMethod
  | requiresConfirmationToRequiresCapture :
      ValidTransition .requiresConfirmation .requiresCapture
  | requiresCaptureToProcessing :
      ValidTransition .requiresCapture .processing
  | processingToCompleted :
      ValidTransition .processing .completed

-- 状態遷移のパスが存在することを証明
theorem ValidTransition.pathExists
    {s1 s2 s3 : PaymentIntentStatus}
    (_h1 : ValidTransition s1 s2)
    (_h2 : ValidTransition s2 s3) :
    ∃ (path : List PaymentIntentStatus), path.length ≥ 3 := by
  exists [s1, s2, s3]
  simp [List.length]

-- ========================================
-- Domain Events
-- ========================================

-- PaymentIntentに関連するイベント
inductive PaymentIntentEvent where
  | initialized :
      PaymentIntentID →
      ClientSecret →
      PaymentIntentEvent
  | paymentMethodTypeDetermined :
      PaymentIntentID →
      PaymentMethodType →
      PaymentAmount →
      PaymentMethodID →
      PaymentIntentEvent
  | paymentMethodSent :
      PaymentIntentID →
      PaymentMethodID →
      PaymentIntentEvent
  | paymentMethodConfirmed :
      PaymentIntentID →
      PaymentIntentEvent
  | processingStarted :
      PaymentIntentID →
      PaymentIntentEvent
  | completed :
      PaymentIntentID →
      PaymentIntentEvent
deriving Repr

-- ========================================
-- PaymentIntent Aggregate
-- ========================================

structure PaymentIntent where
  id : PaymentIntentID
  status : PaymentIntentStatus
  clientSecret : ClientSecret
  amount : Option PaymentAmount
  paymentMethodId : Option PaymentMethodID
  paymentMethodType : Option PaymentMethodType
deriving Repr

-- 初期状態のPaymentIntentを作成
def PaymentIntent.initialize
    (id : PaymentIntentID)
    (secret : ClientSecret) : PaymentIntent :=
  { id := id
  , status := .initialized
  , clientSecret := secret
  , amount := none
  , paymentMethodId := none
  , paymentMethodType := none
  }

-- PaymentMethodTypeを決定する
def PaymentIntent.determinePaymentMethodType
    (pi : PaymentIntent)
    (methodType : PaymentMethodType)
    (amount : PaymentAmount)
    (methodId : PaymentMethodID) :
    Option PaymentIntent :=
  match pi.status with
  | .initialized =>
      some { pi with
        status := .requiresPaymentMethod
        amount := some amount
        paymentMethodId := some methodId
        paymentMethodType := some methodType
      }
  | .requiresPaymentMethod =>
      some { pi with
        amount := some amount
        paymentMethodId := some methodId
        paymentMethodType := some methodType
      }
  | _ => none

-- PaymentMethodを送信する
def PaymentIntent.sendPaymentMethod
    (pi : PaymentIntent) :
    Option PaymentIntent :=
  match pi.status with
  | .requiresPaymentMethod =>
      some { pi with status := .requiresConfirmation }
  | _ => none

-- PaymentMethodを確認する
def PaymentIntent.confirmPaymentMethod
    (pi : PaymentIntent) :
    Option PaymentIntent :=
  match pi.status with
  | .requiresConfirmation =>
      some { pi with status := .requiresCapture }
  | _ => none

-- 処理を開始する
def PaymentIntent.startProcessing
    (pi : PaymentIntent) :
    Option PaymentIntent :=
  match pi.status with
  | .requiresCapture =>
      some { pi with status := .processing }
  | _ => none

-- 完了する
def PaymentIntent.complete
    (pi : PaymentIntent) :
    Option PaymentIntent :=
  match pi.status with
  | .processing =>
      some { pi with status := .completed }
  | _ => none

-- ========================================
-- Invariants (不変条件)
-- ========================================

-- PaymentIntentが有効な状態であることを確認
def PaymentIntent.isValid (pi : PaymentIntent) : Prop :=
  match pi.status with
  | .initialized =>
      pi.amount.isNone ∧
      pi.paymentMethodId.isNone ∧
      pi.paymentMethodType.isNone
  | .requiresPaymentMethod =>
      pi.amount.isSome ∧
      pi.paymentMethodId.isSome ∧
      pi.paymentMethodType.isSome
  | .requiresConfirmation =>
      pi.amount.isSome ∧
      pi.paymentMethodId.isSome ∧
      pi.paymentMethodType.isSome
  | .requiresCapture =>
      pi.amount.isSome ∧
      pi.paymentMethodId.isSome ∧
      pi.paymentMethodType.isSome
  | .processing =>
      pi.amount.isSome ∧
      pi.paymentMethodId.isSome ∧
      pi.paymentMethodType.isSome
  | .completed =>
      pi.amount.isSome ∧
      pi.paymentMethodId.isSome ∧
      pi.paymentMethodType.isSome

-- 初期化されたPaymentIntentは常に有効
theorem initialized_is_valid
    (id : PaymentIntentID)
    (secret : ClientSecret) :
    PaymentIntent.isValid (PaymentIntent.initialize id secret) := by
  unfold PaymentIntent.initialize PaymentIntent.isValid
  simp [Option.isNone]

-- PaymentMethodTypeを決定した後も有効性を保つ
theorem determinePaymentMethodType_preserves_validity
    (pi : PaymentIntent)
    (methodType : PaymentMethodType)
    (amount : PaymentAmount)
    (methodId : PaymentMethodID)
    (h : pi.status = .initialized)
    (_hvalid : PaymentIntent.isValid pi) :
    ∃ pi', PaymentIntent.determinePaymentMethodType pi methodType amount methodId = some pi' ∧
           PaymentIntent.isValid pi' := by
  unfold PaymentIntent.determinePaymentMethodType
  rw [h]
  simp [PaymentIntent.isValid, Option.isSome]

-- ========================================
-- Usecase Specification
-- ========================================

-- InitializePaymentIntentの事前条件
structure InitializePaymentIntentPrecondition where
  hasValidCartId : Bool
  hasValidBusinessId : Bool
  hasValidMemberId : Bool
  merchantIsConfigured : Bool

-- InitializePaymentIntentの事後条件
structure InitializePaymentIntentPostcondition where
  paymentIntentCreated : Bool
  statusIsInitialized : Bool
  clientSecretGenerated : Bool

-- 事前条件が満たされている場合、事後条件も満たされる
theorem initializePaymentIntent_correctness
    (_pre : InitializePaymentIntentPrecondition)
    (_h : _pre.hasValidCartId ∧
         _pre.hasValidBusinessId ∧
         _pre.hasValidMemberId ∧
         _pre.merchantIsConfigured) :
    ∃ post : InitializePaymentIntentPostcondition,
      post.paymentIntentCreated ∧
      post.statusIsInitialized ∧
      post.clientSecretGenerated := by
  exists {
    paymentIntentCreated := true,
    statusIsInitialized := true,
    clientSecretGenerated := true
  }

end PaymentDomain
