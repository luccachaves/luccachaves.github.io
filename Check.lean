import Std

def layers : List (List Nat) :=
[
  [
    0
  ],
  [
    1,
    2,
    16,
    32,
    256,
    512,
    3276
  ],
  [
    5,
    9,
    6,
    10,
    80,
    144,
    96,
    160,
    768,
    3788,
    3779,
    3644,
    3635,
    3532,
    3523,
    3388,
    3379
  ],
  [
    81,
    82,
    97,
    98,
    148,
    152,
    164,
    168,
    208,
    224,
    261,
    262,
    265,
    266,
    517,
    518,
    521,
    522,
    784,
    800,
    4044,
    4035,
    3708,
    3452,
    3763,
    3507,
    3279,
    3135
  ],
  [
    4046,
    4045,
    3998,
    3997,
    4067,
    3943,
    4019,
    3895,
    4039,
    3991,
    3834,
    3833,
    3710,
    3709,
    3578,
    3577,
    3454,
    3453,
    3311,
    3263,
    83,
    212,
    267,
    523,
    420,
    676,
    848,
    808
  ],
  [
    4090,
    3966,
    4089,
    3965,
    4047,
    4071,
    3999,
    4023,
    3327,
    339,
    468,
    299,
    428,
    595,
    724,
    555,
    684
  ],
  [
    4094,
    4093,
    4079,
    4031,
    3839,
    3583,
    851
  ],
  [
    4095
  ]
]
def sub (a b : Nat) : Bool := (a &&& b) == a

-- Strict inclusion must strictly increase the layer index.
def ordered (L : List (List Nat)) : Bool :=
  L.enum.all fun (i,r) => r.all fun a =>
    L.enum.all fun (j,s) => s.all fun b =>
      !(sub a b) || a == b || i < j

-- Endpoints of chains through the processed layers, all comparable with x.
def endpoints (L : List (List Nat)) (x : Nat) : List Nat :=
  L.foldl (fun prev row => row.filter fun b =>
    (sub x b || sub b x) && prev.any (fun a => sub a b)) [0]

def covers (L : List (List Nat)) (x : Nat) : Bool :=
  L.any (fun row => row.contains x) || !(endpoints L x).isEmpty

def shape (L : List (List Nat)) : Bool :=
  L.map List.length == [1,7,17,28,28,17,7,1] &&
  L.join.eraseDups.length == 106 &&
  L.join.all (fun a => a / 1024 == 0 || a / 1024 == 3)

-- Empty, nonempty proper, full block, respectively.
def testBlock (b : Nat) : Bool :=
  (List.range 1024).all (fun x => covers layers (x + 1024*b))

theorem sizeAndBlock : shape layers = true := by native_decide
theorem chainBoundCheck : ordered layers = true := by native_decide
theorem emptyBlock : testBlock 0 = true := by native_decide
theorem partialBlock : testBlock 1 = true := by native_decide
theorem fullBlock : testBlock 3 = true := by native_decide

-- Explicit test of every 12-bit mask, including the other singleton.
theorem allMasks : (List.range 4096).all (covers layers) = true := by native_decide

theorem conditionalLower (a b c d e f g h : Nat)
    (ha : 1 ≤ a) (hb : 7 ≤ b) (hc : 17 ≤ c) (hd : 20 ≤ d)
    (he : 20 ≤ e) (hf : 17 ≤ f) (hg : 7 ≤ g) (hh : 1 ≤ h) :
    90 ≤ a+b+c+d+e+f+g+h := by omega
#print axioms allMasks
#print axioms conditionalLower
