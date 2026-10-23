# 1. Overview

Tolza provides two complementary mechanisms for memory access:

- **Pointers** provide low-level memory addressing, including heap allocations, pointer arithmetic, and interoperability with external code.
- **Capabilities** provide statically checked access rights to memory regions, controlling shared reads and exclusive mutable access.

Tolza does not require a garbage collector. Memory ownership, memory addressing, and access control are separate concerns.

A pointer identifies an address and carries pointer provenance according to the language's pointer rules. A capability grants controlled access to a memory region and records the origin and access rights required by the compiler.

The language distinguishes three fundamental concepts:

- **Ownership:** determines responsibility for a value's lifetime and destruction.
- **Access rights:** determine which operations are permitted on a memory region.
- **Provenance:** identifies the origin of a pointer or capability and constrains the accesses that can be derived from it.

A `ref` capability provides shared read access. A `mut` capability provides exclusive read/write access. Neither capability implies ownership of the underlying value.

The compiler enforces capability rules statically. Raw pointer operations remain outside ordinary capability guarantees and must not be used to bypass those guarantees in safe code.

# 2. Pointers
Pointers provide direct memory addressing and support low-level operations that are not available through ordinary capabilities.

**EBNF**
```ebnf
pointer = "ptr", "'", type ;
```

A pointer does not grant the access guarantees of a `ref` or `mut` capability. Its validity depends on the allocation, provenance, alignment, and other applicable memory rules.

## 2.1. opaque pointer
a opaque pointer `ptr'opaque`, is a untyped memory address, suitable for low-level operations and C interoperability (`ptr'opaque` <=> `void*`).


## 2.1. Heap Allocation

To allocate a value to the heap then return the pointer at the start of the allocated memory region, use the `new` operator.

**EBNF**
```ebnf
new_ptr = "new", "ptr", "'", type, "()";
```
**e.g.**
```rust
var monument = new ptr'Monument()
```

The pointer identifies the allocated object. Ownership and destruction remain governed by Tolza's ownership and deallocation rules.

> For more information about `deallocation and lifetime`, check [Language-memory-deallocation-and-lifetime]

Raw pointers can also be obtained from existing variables (not recommended):

```rust
var a: s32 = 100
var p: ptr's32 = addr'a
var b: s32 = val'p
```

Here, `p` stores an address associated with `a`. Reading through `p` does not create a capability and does not establish shared or exclusive access rights.

A raw pointer cannot be converted into a `ref` or `mut` capability merely because its address appears valid. Capability creation requires an operation that establishes the required access rights and provenance.

> For more information about `capability`, check [Capabilities](#3-capabilities)

## 2.2. Pointer Operations

Pointer operations use explicit syntax rather than ordinary arithmetic notation.

| Operation | Syntax | Result |
|---|---|---|
| Index offset | `p\at(i)` | `ptr'T` |
| Read pointed value | `p\val` | `T` |
| Get size | `p\size` | `usize`, where applicable to fat pointers |
| Move pointer position | `p\offset(i)` | `ptr'T` |
| Pointer difference | `p1\diff(p2)` | `ptrdiff` |

> The `\` operator is a reflection operator

> For more information about `reflection`, check [reflection](Language-reflection)

The exact validity conditions for these operations depend on the pointer's provenance, the referenced allocation, and the operation performed.

Pointer arithmetic does not itself establish that the resulting address can be dereferenced.

Raw pointer dereferencing and mutation must follow Tolza's low-level memory safety rules. Operations that cannot be proven safe statically must be restricted to an explicitly unsafe context or otherwise require an equivalent safety mechanism.

## 2.3. Raw Pointer Guarantees

Raw pointers do not automatically inherit capability guarantees.

A raw pointer:

- Does not grant shared or exclusive capability rights.
- Cannot recover an invalidated capability.
- Cannot restore a suspended capability.
- Cannot acquire capability guarantees merely by pointing into a governed region.
- Does not automatically inherit the access restrictions of a containing structure.
- Does not make an invalid address valid through pointer arithmetic alone.

Copying a raw pointer copies its address and applicable provenance. It does not copy the target object or create an independent allocation.

Raw pointers may alias other pointers and capabilities. Consequently, unsafe operations through raw pointers must respect the applicable memory safety rules. The compiler must not assume that arbitrary raw pointer accesses preserve the exclusivity of an active mutable capability.

# 3. Capabilities

Capabilities provide controlled access to an existing value or memory region.

> Tips: if you are new: Consider a capability as an access authorisation (write, read) that can be revoked based on the most recent use, or which generates sub-authorisations (sub-capabilities).

> Tips: if you are from Rust: Consider capabilities as simplified borrow.

> Tips: if you are from C/C++: Consider capabilities as special pointers with access and aliasing protection.

Tolza defines two primary capability modes:

| Capability | Access rights
|-|-|-|
| `ref` | Shared read access
| `mut` | Exclusive read/write access

**EBNF**
```ebnf
capability_declaration = mode, name, "=", expression ;
mode = "ref" | "mut";
```

A capability records its origin, governed region, access rights, and applicable lifetime constraints.

Capabilities do not necessarily own the memory they govern. Their validity depends on the continued validity of the underlying value and the rules governing their origin.

## 3.1. Shared Capabilities

A `ref` capability provides read-only access to its governed region.

Multiple compatible `ref` capabilities may coexist when their lifetimes and regions permit shared access.

```rust
var counter = 10

ref first = counter
ref second = counter

print(first)
print(second)
```

Both capabilities provide read access to the same value.

Shared access does not permit mutation through either capability. A conflicting mutable capability cannot become active over the same region while the shared capabilities remain actively usable.

## 3.2. Mutable Capabilities

A `mut` capability provides exclusive read/write access to its governed region.

```rust
var counter = 0

mut m = counter
m += 1
m += 1
```

A mutable capability cannot coexist with another independently usable capability that grants conflicting access to an overlapping region.

The exclusivity guarantee applies to the region governed by the capability, not automatically to every allocation reachable from that region.

Creating a mutable capability over a region requires that the compiler establish the required exclusivity.

### 3.2.1. Mutable capability on type constant

A type marked constant with the modifier `$` forbid any modification of the concerned type.

This is a exception of the mutable capabiliy governed region.

**How a mutable field/param/variable manage a constant type ?**

Assume a constant complex type with his inner type modifiable : `$[Item; _]`
- The list can't be modified on his size and capacity, but items seems to be mutables.

Assume a function with a parameter of the same type : `fn get_item(mut items: $[Item; _], ref name: str) -> Item(items)?`
- `get_item` take a list of items and a name to find the item, the result is optional item with the same borrow as the items parameter.
- `items` parameter pass by mutation, but the mutation can only be on inner type Item, because the list is marked constant `$`

The parameter type `$[Item; _]` is a mutability exception:
- The parameter stay mutable by default (by the passmode) on all non constant types
- The list is constant `$`, so the list is not mutable, the list is considered like a partial `mut` with the read access only.
- The inner type Item stay mutable thanks to the passmode `mut`.

**Why the constant list is not considered as a reference ?**
- Because consider the list as reference will be a capability violation for the mutable Item.
- A reference capability (the list) cannot permit a mutable sub capability (Item).
 
**Why not pass the parameter as reference `ref` directly ?**
- Because the list and all types (const marked or not), they will be a reference.
- All types (list and Item) cannot be modified.

> Tips: consider the const modifier `$` as a write prohibition on mutable capability.


## 3.3. Capability Creation

A capability is created through an operation that establishes both its access rights and its relationship to the underlying memory.

```rust
var counter = 0
mut m = counter

m += 1
```

While `m` holds exclusive access, an ordinary direct access to `counter` invalid that exclusivity.

```rust
var counter = 0
mut m = counter

use(counter) // m invalided.
use(m)       // m cannot be resumed.
```

## 3.4. Capability Validity

Capability validity is determined by three distinct conditions:

1. **Lifetime validity:** the underlying value or allocation remains alive.
2. **Access validity:** the capability's access rights are currently available.
3. **Origin validity:** the capability has not been permanently invalidated by a move, destruction, or another operation that invalidates its origin.

A capability may remain valid but temporarily suspended. A suspended capability cannot be used until the conflicting subordinate access ends.

A permanently invalidated capability cannot be resumed.

# 4. Sub-Capabilities and Reborrowing

Tolza allows a capability to produce subordinate capabilities for deterministic subregions of its governed region.

Examples include:

- Structure fields.
- Array elements.
- Collection elements.
- Slices and other explicitly defined memory subregions.

A subordinate capability records its relationship to its parent and is constrained by the parent's region and lifetime.

## 4.1. Sub-Capability Creation

```rust
var col = [1, 2, 3, 4]

mut m = col
mut first = m[0]
```

Here, `m` governs the collection, while `first` governs the first element.

The two capabilities are related: `first` does not establish an independent right to access the element outside the parent's authority.

Creating a subordinate mutable capability suspends the parent's access to the overlapping region for the duration of the subordinate capability.

The parent remains valid and may regain its access when the subordinate capability ends.

## 4.2. Allowed Sub-Capability Modes

| Parent | Sub-capability | Allowed |
|-|-|-|
| `mut` | `mut` | Yes, subject to exclusivity |
| `mut` | `ref` | Yes, subject to suspension of conflicting parent access |
| `ref` | `mut` | No |
| `ref` | `ref` | Yes |

The table describes subordinate capabilities. It does not authorize independent overlapping mutable capabilities.

## 4.3. Reborrowing

A reborrow creates a temporary capability derived from an existing capability.

```rust
var value = 10

mut parent = value
mut child = parent // parent temporary suspended

use(child)

// The child capability ends when its lifetime permits.

use(parent) // child invalided, parent restore
```

The intended semantics are:

1. `parent` grants exclusive access to the value.
2. `child` temporarily receives subordinate access.
3. While `child` is actively borrowed, conflicting use of `parent` is prohibited.
4. When the child capability ends, `parent` regains its access, provided it remains valid.

A reborrow is not an independent duplicate of the parent's mutable rights.

The parent and child may have the same capability type while having different origins and access constraints.

## 4.4. Ending a Reborrow

A reborrow ends when its lifetime constraints permit the subordinate access to cease.

The compiler may infer the end of a capability from the last relevant use of the subordinate capability, subject to control flow, escape analysis, and other lifetime constraints.

An explicit scope can also delimit a reborrow:

```rust
var value = 10
mut parent = value

{
    mut child = parent
    child += 1
}

// The child capability has ended.

parent += 1
```

The syntax above illustrates the intended semantics. The exact implementation must distinguish a reborrow from a move or an independent copy.

A parent must not be permanently invalidated merely because it has been reborrowed.

## 4.5. Parent and Child Invalidation

The following rules apply:

- Ending a child capability restores the parent's access when no other conflict remains.
- Permanently invalidating a parent invalidates its dependent subordinate capabilities.
- A child cannot outlive the memory or origin on which it depends.
- A child cannot expand its access rights beyond those granted by its parent.
- Access through the parent is prohibited while an incompatible child capability remains active.

These rules separate temporary access suspension from permanent capability invalidation.

## 4.6. Disjoint Subregions

Capabilities may coexist over distinct, non-overlapping subregions.

```rust
facet Point {
    x: s32 = 0,
    y: s32 = 0
}

var p = Point

mut mx = p.x
mut my = p.y

mx = 10
my = 20
```

If Tolza establishes that `x` and `y` occupy disjoint governed regions, both mutable capabilities may be active simultaneously.

For dynamically indexed collections, the compiler must establish non-overlap or require an explicit runtime check or separation operation.

```rust
var col = [1, 2, 3, 4]
mut m = col

mut first = m[0]
mut second = m[1]
```

The two capabilities govern different elements when the indexing semantics establish that the elements are distinct.

The compiler must reject or otherwise safely handle cases in which overlapping mutable regions cannot be ruled out.

# 5. Capability Provenance

Every capability tracks its origin and the region over which it grants access.

Derived capabilities inherit the applicable constraints of their origin. Deriving a capability does not create authority beyond that of the original capability.

A capability's provenance allows the compiler to reason about:

- The underlying value or allocation.
- The governed memory region.
- The parent-child relationship between capabilities.
- The validity and lifetime of derived capabilities.
- Whether two capabilities overlap.
- Whether an access conflicts with an active capability.

Raw pointers and capabilities follow different access rules. Pointer provenance alone does not grant capability rights.

A raw pointer derived from a capability does not preserve the capability's access guarantees automatically. Conversely, the existence of a raw pointer does not authorize the compiler to assume that the referenced memory is independent of active capabilities.

# 6. Capability Invalidation

Capability invalidation permanently removes the right to use a capability. It must be distinguished from temporary suspension, which preserves the capability for later reuse.

## 6.1. Invalidation Rules

| Operation | Effect |
|---|---|
| Read through a compatible `ref` | Preserves compatible capabilities |
| Read through an active `mut` | Permitted while exclusive access is maintained |
| Write through an active `mut` | Preserves that capability if its origin and lifetime remain valid |
| Create a shared capability | Suspends conflicting mutable access for the capability's duration |
| Create a mutable capability | Suspends conflicting parent access for the capability's duration |
| End a subordinate capability | Restores parent access when permitted |
| Move an origin using `move=` | Invalidates capabilities dependent on the moved origin |
| Destroy an allocation or end its lifetime | Invalidates capabilities into that allocation |
| Explicitly drop a capability | Ends that capability's availability |
| End a scope | Ends capabilities whose lifetimes are limited to that scope |
| Invalidate a parent capability | Invalidates dependent subordinate capabilities |

These rules apply to the relevant origin and governed region. Independent fields may be treated as distinct regions when the compiler can establish that they do not overlap.

## 6.2. Direct Access to an Origin

Direct access to a source variable must obey the capabilities currently governing its memory.

```rust
var value = 10

mut m = value

use(value) // Rejected if it conflicts with m.
use(m)     // Valid while m retains exclusive access.
```

A conflicting direct access is rejected rather than being treated as an implicit revocation mechanism.

After the mutable capability ends, the source may become accessible again, provided the underlying value remains alive and no other conflicting capability exists.

## 6.3. Collection and Subregion Invalidation

A subordinate capability depends on the validity of its parent and the continued existence of its governed region.

```rust
var col = [1, 2, 3, 4]

mut m = col
mut slice = m[0..2]
mut element = slice[0]
```

If an operation permanently invalidates the origin of `m`, the dependent capabilities `slice` and `element` become invalid as well.

Operations that may relocate collection storage, such as reallocation, must respect outstanding capabilities into that storage. The compiler or runtime must prevent relocation while incompatible capabilities remain active, or require an explicit operation that safely ends those borrows.

# 7. Function Parameters and Capabilities

Function parameter modes express access rights and participate in static capability checking.

```rust
fn inspect(ref value: s32) {
    // Shared read access.
}

fn modify(mut value: s32) {
    value += 1
}
```

A `ref` parameter grants shared read access for the relevant duration. A `mut` parameter grants exclusive mutable access for the relevant duration.

Passing a capability to a function must not silently create an independent conflicting capability.

## 7.1. Reborrowing at Function Calls

A function call may receive a temporary reborrow of an existing capability.

```rust
fn modify(mut value: s32) {
    value += 1
}

var counter = 10
mut m = counter

modify(m)
modify(m)

use(m)
```

The intended behavior is:

1. Each call receives temporary mutable access derived from `m`.
2. The function may modify the governed value within its permitted access rights.
3. The temporary parameter capability ends when the call's capability requirements permit.
4. The caller's capability becomes usable again if it remains valid.

This behavior allows capabilities to be composed through functions without transferring ownership unnecessarily.

The exact parameter syntax and inference rules must distinguish a reborrow from moving or independently copying a capability.

## 7.2. Aliasing Across Parameters

Different parameter names do not imply different memory regions.

```rust
fn process(mut a: s32, mut b: s32) {
    // The compiler must establish that the accesses are compatible.
}
```

The compiler must reject calls that would provide conflicting mutable access to overlapping regions.

Two shared parameters may refer to the same region when their access rights and lifetimes permit it.

Function signatures must expose the origin and region relationships needed for static checking.

## 7.3. Returning Capabilities

A function returning a capability must declare the origin from which the returned capability may derive.

```rust
fn return_mut(mut a: s32) -> mut's32(a) {
    return a
}
```

This declaration identifies the permitted origin of the returned mutable capability.

The compiler must ensure that the returned capability does not outlive its origin and that the return does not leave conflicting mutable capabilities active.

When the capability is returned, the caller must treat the corresponding argument access according to the declared transfer or reborrow semantics.

If multiple origins are possible, the function's signature must declare the permitted origin relationships sufficiently precisely for the compiler to enforce lifetime and aliasing constraints.

# 8. Ownership, Copy, and Move Semantics

Ownership and capability rights are separate concepts.

Copying a value does not automatically duplicate capability rights. Moving a value transfers ownership according to the type's rules and invalidates capabilities that depend on the moved origin.

## 8.1. Copying Values and Capabilities

| Object | Copy semantics |
|---|---|
| Copyable scalar value | Creates an independent value |
| Raw pointer | Copies the address and applicable provenance |
| `ref` capability | May create another shared capability when permitted by the capability rules |
| `mut` capability | Cannot be duplicated as an independent mutable capability |
| Value reached through `mut` | May be copied into an independent value if its type supports copying |

Copying the value behind a mutable capability is distinct from copying the capability itself.

For example, copying an integer into a new variable creates a separate integer value. It does not create another mutable capability into the original integer.

## 8.2. Moving Values

A move transfers a value according to Tolza's ownership rules.

```rust
var source = SomeValue
var destination = move=source
```

After the move, the source cannot be used as though it still owned the moved value.

Capabilities that depend on the moved origin must be invalidated unless the language defines a specific transfer of those capabilities as part of the move operation.

Copying a raw pointer or retaining an address does not restore the validity of capabilities invalidated by the move.

## 8.3. Types Containing Capabilities

The behavior of a structure containing `ref`, `mut`, or raw pointer fields must be defined according to the semantics of those fields and the containing type.

A shared-reference field may be copied when its capability rules permit it.

A mutable-capability field must not be duplicated in a way that creates independent conflicting mutable access.

A raw pointer field copies its address, not the pointed-to value.

A type's copy or clone behavior must not implicitly manufacture new access rights to an existing memory region.

# 9. Raw Pointers and Capability Safety

Raw pointers enable low-level operations that are not fully governed by the ordinary capability checker.

Consequently, safe capability guarantees require a clear boundary between ordinary safe operations and raw pointer operations that may violate those guarantees.

## 9.1. Unsafe Operations

An unsafe raw pointer write may modify memory governed by a capability without going through that capability.

```rust
var value = 10
mut m = value

var p = addr'value

// Unsafe raw pointer mutation, if permitted by Tolza.
```

If such an operation can access the same memory, the compiler cannot continue to assume that all accesses obey the active capability rules unless the language provides a mechanism that establishes that fact.

Tolza must therefore define one or more of the following mechanisms:

- An unsafe context in which the programmer assumes responsibility for the relevant memory safety requirements.
- Explicit invalidation or suspension of capabilities affected by a raw memory operation.
- Restrictions preventing raw access to regions whose guarantees must remain active.
- A verified mechanism for establishing that raw accesses do not conflict with active capabilities.

A raw pointer must never be treated as automatically safe merely because it was obtained from a valid variable.

## 9.2. Raw Pointer Members

A raw pointer stored inside a structure governed by `mut` remains a raw pointer.

The containing capability governs the structure's own region. It does not automatically govern the allocation reachable through the raw pointer.

```rust
facet Node {
    value: s32 = 0,
    next: ptr'Node
}
```

A mutable capability over a `Node` governs the region containing its fields, subject to the language's layout and subregion rules.

It does not automatically grant exclusive access to the node referenced by `next`.

Any dereference of `next` must independently satisfy Tolza's pointer validity and memory safety requirements.

# 10. Compiler Guarantees and LLVM

Capabilities are language-level guarantees. The compiler may use established access restrictions to generate efficient machine code, but optimization assumptions must reflect the actual semantics of Tolza.

LLVM's `noalias` attribute must not be emitted merely because a parameter is declared `mut`.

Before emitting aliasing attributes or metadata, the compiler must establish that the relevant memory accesses satisfy LLVM's aliasing requirements for the applicable scope and duration.

In particular, the compiler must account for:

- Capability origins and governed regions.
- Parent-child relationships and reborrowing.
- The duration of exclusive access.
- Accesses through derived pointers.
- Raw pointer reads and writes.
- Aliasing between function arguments.
- Moves, returned capabilities, and invalidated origins.
- The effects of unsafe operations and external functions.

Two `ref` parameters may alias unless Tolza explicitly guarantees otherwise.

Two `mut` parameters must not be assumed disjoint unless the compiler can establish that their governed regions do not overlap and that the guarantee remains valid for the relevant accesses.

Raw pointer operations must not be ignored when establishing aliasing guarantees. If the compiler cannot prove that the required conditions hold, it must not emit metadata that asserts stronger guarantees.

Incorrect aliasing metadata may permit LLVM to generate code whose behavior differs from the behavior required by the source language.

# 11. Core Invariants

Tolza's memory model is based on the following invariants:

1. Pointers provide memory addressing ; capabilities provide tracked access rights.
2. Ownership, provenance, and access rights are distinct concepts.
3. A `ref` capability provides shared read access to its governed region.
4. A `mut` capability provides exclusive read/write access to its governed region.
5. Overlapping mutable accesses cannot be independently active when they conflict.
6. A reborrow creates subordinate access rather than an independent duplicate of mutable rights.
7. A parent capability may be suspended without being permanently invalidated.
8. Ending a reborrow restores parent access when the parent and its origin remain valid.
9. Invalidating a parent invalidates dependent subordinate capabilities.
10. A capability cannot outlive the value or allocation on which it depends.
11. Raw pointers cannot acquire, recover, or reactivate capability guarantees merely by pointing to a valid address.
12. Copying a pointer does not create an independent target or additional capability rights.
13. Moving a value must respect ownership and capability invalidation rules.
14. Function calls and returns must preserve the declared origin and access constraints.
15. Raw pointer operations must not silently violate guarantees assumed by safe code.
16. LLVM aliasing attributes and metadata must be justified by guarantees actually established by the compiler.

Together, these invariants define Tolza's separation between low-level memory addressing and statically checked access control. The model permits low-level programming while making ordinary access rights explicit and amenable to static verification.