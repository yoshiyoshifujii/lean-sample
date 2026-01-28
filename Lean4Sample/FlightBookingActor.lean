/-!
# Flight Booking Actor Model (Specification Sketch)

時間・場所・機体・座席の組で、同一座席を予約できるのは一人のみ、
という制約をActorモデルとして捉え、Leanで仕様として表現する。
-/

namespace FlightBooking

/-! ## Domain -/

structure Time where
  value : Nat
  deriving DecidableEq, Repr

structure Location where
  code : String
  deriving DecidableEq, Repr

structure Aircraft where
  tailNumber : String
  deriving DecidableEq, Repr

structure Seat where
  row : Nat
  column : String
  deriving DecidableEq, Repr

structure Person where
  id : String
  deriving DecidableEq, Repr

/-! ## Actor identity (時間×場所×機体×座席) -/

structure BookingKey where
  time : Time
  origin : Location
  destination : Location
  aircraft : Aircraft
  seat : Seat
  deriving DecidableEq, Repr

/-! ## Seat Actor State -/

abbrev SeatState := Option Person

inductive Command where
  | reserve (p : Person)
  | cancel (p : Person)
  deriving Repr

inductive Reply where
  | ok
  | rejected
  deriving Repr

/-!
単一座席Actorの遷移仕様:
  - reserve は空席のときのみ成功
  - cancel はその人が予約しているときのみ成功
-/
def stepSeat' (s : SeatState) (c : Command) : SeatState × Reply :=
  match s, c with
  | none, Command.reserve p => (some p, Reply.ok)
  | some p, Command.reserve _ => (some p, Reply.rejected)
  | some p, Command.cancel q => if p = q then (none, Reply.ok) else (some p, Reply.rejected)
  | none, Command.cancel _ => (none, Reply.rejected)

/-! ## System State (Actor map) -/

abbrev SystemState := BookingKey -> SeatState

def stepSystem (state : SystemState) (key : BookingKey) (cmd : Command) : SystemState × Reply :=
  let (nextSeat, reply) := stepSeat' (state key) cmd
  (fun k => if k = key then nextSeat else state k, reply)

/-! ## Invariant: 一つの座席に対して予約者は高々一人 -/

def ReservedBy (state : SystemState) (key : BookingKey) (p : Person) : Prop :=
  state key = some p

theorem reserved_unique
  (state : SystemState) (key : BookingKey) (p q : Person) :
  ReservedBy state key p -> ReservedBy state key q -> p = q := by
  intro hp hq
  unfold ReservedBy at hp hq
  -- both sides are `some _`, so they must be equal
  simpa [hp] using hq

/-!
Actorモデルとしては、座席Actorの状態が `Option Person` であることが
「一人だけ予約可能」という制約の本質的な仕様になっている。
-/

end FlightBooking
