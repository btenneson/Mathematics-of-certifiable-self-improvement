import Std

/- Distributed Oracular Network 001. Uniform settlement over finite private inputs.
The checker has access to both authoritative lists. An isolated solver does not.
History records the indices disclosed, with both bits and the result available.
The schedule is fixed across the worlds compared. -/
namespace DON

inductive Side where | a | b
  deriving DecidableEq
open Side
abbrev World := Side → List Nat

def bit (w : World) (s : Side) (n : Nat) : Bool := (w s).contains n

def target (w : World) (n : Nat) : Bool := bit w a n == bit w b n

structure Receipt where
  left : Bool
  right : Bool
  answer : Bool
  deriving DecidableEq, Repr

-- Each bank supplies one membership bit. The join has no access to the lists.
def join (x y : Bool) : Receipt := ⟨x, y, x == y⟩
def issue (w : World) (n : Nat) : Receipt := join (bit w a n) (bit w b n)

-- The checker compares the deposits with authoritative data, then checks the claim.
def check (w : World) (n : Nat) (r : Receipt) : Bool :=
  (r.left == bit w a n) && (r.right == bit w b n) &&
    (r.answer == (r.left == r.right))

theorem accepts (w : World) (n : Nat) : check w n (issue w n) = true := by
  simp [check, issue, join]

theorem sound (w : World) (n : Nat) (r : Receipt) (h : check w n r = true) :
    r.answer = target w n := by
  simp [check] at h
  rcases h with ⟨⟨hx, hy⟩, hz⟩
  rw [hz, hx, hy]
  rfl

-- A finite public ledger represented as a lookup function.
abbrev Ledger := Nat → Option Receipt
def ledger (H : List Nat) (w : World) : Ledger :=
  fun i => if i ∈ H then some (issue w i) else none

abbrev View := List Nat × Ledger
def localView (s : Side) (H : List Nat) (w : World) : View := (w s, ledger H w)
abbrev PairView := View × View
def connected (H : List Nat) (w : World) : PairView :=
  (localView a H w, localView b H w)

-- Pointwise ignorance is the lack of ANY uniformly correct decoder at this index.
def Ignorant {V : Type} (view : World → V) (n : Nat) : Prop :=
  ¬ ∃ f : V → Bool, ∀ w, f (view w) = target w n

def Oracle {V : Type} (view : World → V) : Prop :=
  ∃ f : V → Nat → Bool, ∀ w n, f (view w) n = target w n

def Minimum {V : Type} (view : World → V) : Prop :=
  ∀ n, ¬ Ignorant view n

theorem oracle_minimal {V : Type} {view : World → V} (h : Oracle view) :
    Minimum view := by
  obtain ⟨f, hf⟩ := h
  exact fun n bad => bad ⟨fun v => f v n, fun w => hf w n⟩

def escrow (p : PairView) (n : Nat) : Receipt :=
  join (p.1.1.contains n) (p.2.1.contains n)

theorem certified (H : List Nat) (w : World) (n : Nat) :
    check w n (escrow (connected H w) n) = true := accepts w n

theorem network_oracle (H : List Nat) : Oracle (connected H) :=
  ⟨fun p n => (escrow p n).answer, fun w n => sound w n _ (certified H w n)⟩

-- Change just one membership bit on the opposite bank.
def toggle (xs : List Nat) (n : Nat) : List Nat :=
  if n ∈ xs then xs.filter (· != n) else n :: xs

theorem toggle_here (xs : List Nat) (n : Nat) :
    (toggle xs n).contains n = !(xs.contains n) := by
  apply Bool.eq_iff_iff.mpr
  by_cases h : n ∈ xs <;> simp [toggle, h]

theorem toggle_away (xs : List Nat) (i n : Nat) (ne : i ≠ n) :
    (toggle xs n).contains i = xs.contains i := by
  apply Bool.eq_iff_iff.mpr
  by_cases h : n ∈ xs <;> simp [toggle, h, ne, Ne.symm ne]

def change (w : World) (s : Side) (n : Nat) : World :=
  fun t => if t = s then w t else toggle (w t) n

theorem indistinguishable (w : World) (s : Side) (H : List Nat) (n : Nat)
    (fresh : n ∉ H) :
    localView s H w = localView s H (change w s n) := by
  have same : ledger H w = ledger H (change w s n) := by
    funext i
    by_cases hi : i ∈ H
    · have ne : i ≠ n := by intro e; subst i; exact fresh hi
      have hb (t : Side) : bit (change w s n) t i = bit w t i := by
        unfold bit change
        split
        · rfl
        · exact toggle_away _ _ _ ne
      simp [ledger, issue, hb]
    · simp [ledger, hi]
  exact Prod.ext (by change w s = change w s n s; simp [change]) same

theorem opposite (w : World) (s : Side) (n : Nat) :
    target (change w s n) n ≠ target w n := by
  have flip (x y : Bool) : ((!x) == y) ≠ (x == y) ∧ (x == (!y)) ≠ (x == y) := by
    cases x <;> cases y <;> decide
  cases s
  · simp only [target, bit, change, if_pos rfl, if_neg (show b ≠ a by decide), toggle_here]
    exact (flip _ _).2
  · simp only [target, bit, change, if_pos rfl, if_neg (show a ≠ b by decide), toggle_here]
    exact (flip _ _).1

-- Ambiguity relative to each actual input, not just worst-case nondecodability.
def Ambiguous {V : Type} (view : World → V) (w : World) (n : Nat) : Prop :=
  ∃ u, view w = view u ∧ target u n ≠ target w n

theorem ambiguity_ignorance {V : Type} {view : World → V} {w : World} {n : Nat}
    (h : Ambiguous view w n) : Ignorant view n := by
  obtain ⟨u, same, diff⟩ := h
  rintro ⟨f, hf⟩
  apply diff
  rw [← hf u, ← hf w, same]

theorem fresh_ambiguity (s : Side) (H : List Nat) (w : World) (n : Nat)
    (fresh : n ∉ H) : Ambiguous (localView s H) w n :=
  ⟨change w s n, indistinguishable w s H n fresh, opposite w s n⟩

-- Exact characterization, including the converse for disclosed targets.
theorem isolated_ignorance (s : Side) (H : List Nat) (n : Nat) :
    Ignorant (localView s H) n ↔ n ∉ H := by
  constructor
  · intro bad mem
    apply bad
    refine ⟨fun v => ((v.2 n).map Receipt.answer).getD false, ?_⟩
    intro w
    simp [localView, ledger, mem, issue, join, target]
  · intro fresh
    exact ambiguity_ignorance (fresh_ambiguity s H (fun _ => []) n fresh)

theorem every_world (H : List Nat) (w : World) (n : Nat) :
    (¬ Ambiguous (connected H) w n) ∧
    (∀ s, Ambiguous (localView s H) w n ↔ n ∉ H) := by
  refine ⟨fun h => oracle_minimal (network_oracle H) n (ambiguity_ignorance h), ?_⟩
  intro s
  exact ⟨fun h => (isolated_ignorance s H n).mp (ambiguity_ignorance h),
    fresh_ambiguity s H w n⟩

#print axioms every_world

def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

theorem bounded (H : List Nat) (n : Nat) (h : n ∈ H) : n ≤ (total H) := by
  induction H with
  | nil => simp at h
  | cons x xs ih =>
    simp only [List.mem_cons] at h
    simp only [total]
    rcases h with e | m
    · omega
    · have := ih m
      omega

theorem unbounded_ignorance (s : Side) (H : List Nat) (k : Nat) :
    ∃ n, k < n ∧ Ignorant (localView s H) n := by
  refine ⟨(total H) + k + 1, by omega, (isolated_ignorance _ _ _).mpr ?_⟩
  intro m
  have := bounded _ _ m
  omega

theorem distributed_minimum (H : List Nat) :
    Oracle (connected H) ∧ Minimum (connected H) ∧
    (∀ s, ¬ Oracle (localView s H) ∧ ¬ Minimum (localView s H)) ∧
    (∀ s n, Ignorant (localView s H) n ↔ n ∉ H) := by
  refine ⟨network_oracle H, oracle_minimal (network_oracle H), ?_,
    fun s n => isolated_ignorance s H n⟩
  intro s
  obtain ⟨n, _, hn⟩ := unbounded_ignorance s H 0
  have h : ¬ Minimum (localView s H) := fun m => m n hn
  exact ⟨fun o => h (oracle_minimal o), h⟩

#print axioms distributed_minimum
#print axioms unbounded_ignorance
#print axioms certified
#print axioms sound
end DON
