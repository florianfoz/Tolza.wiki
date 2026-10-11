# 1. Overview

Tolza provides two complementary mechanisms for memory access:

- **Pointers** provide low-level access to memory, including heap allocations and arbitrary addresses.
- **Capabilities** provide statically checked access rights to a memory region, preventing conflicting accesses.

Tolza does not use a garbage collector. Memory management and access control are distinct concerns: a pointer determines how memory is addressed, while a capability determines which accesses are permitted.

A `ref` or `mut` is implicitly a pointer with tracked provenance and enforced access rights. Capabilities can govern stack- or heap-allocated memory.

# 2. Pointers

Pointers provide direct memory access and are not governed by the capability checker in the same way as `ref` and `mut`.

| Type | Purpose |
|---|---|
| `ptr'T` | Raw pointer to a value of type `T` |
| `uptr'T` | Unique pointer, transferred using `move=` |
| `sptr'T` | Shared pointer with reference counting |
| `ptr'u0` | Untyped memory address, useful for C interoperability |

## 2.1. Heap Allocation

Use `new` to allocate memory on the heap.

```text
var monument: ptr'City::Monument =
  new ptr'City::Monument()
```

Raw pointers can also address existing variables, although capabilities should be preferred when access guarantees are required.

```text
var a: i32 = 100
var p: ptr'i32 = addr'a
var b: i32 = val'p
```

Pointers to `ref` and `mut` capabilities are forbidden. A raw pointer cannot recover a capability or acquire its guarantees retroactively.

## 2.2. Pointer Operations

Pointer arithmetic uses explicit operations rather than standard arithmetic notation.

| Operation | Syntax | Result |
|---|---|---|
| Index offset | `p'at(i)` | `ptr'T` |
| Read pointed value | `val'p` | `T` |
| Get size | `size'p` | `usize`, for fat pointers |
| Move pointer position | `p'offset(i)` | `ptr'T` |
| Pointer difference | `p1 <-> p2` | `ptrdiff` |

Raw pointers remain necessary for low-level operations, such as hardware access and C interoperability. They do not provide the access guarantees of capabilities.

# 3. Capabilities

Capabilities provide controlled access to an existing memory region or a determinable value. Their rules apply independently of the region's allocation strategy.

| Capability | Access | Declaration |
|---|---|---|
| `ref` | Shared read access | `ref r = x` |
| `mut` | Exclusive read/write access | `mut m = x` |

Multiple compatible `ref` capabilities may coexist. A `mut` requires exclusive access to its governed region.

## 3.1. Capability Creation

A capability and its underlying pointer are created together. An independently created raw pointer cannot later be wrapped in a `ref` or `mut`.

```text
var counter = 0
mut m = counter

m += 1

ref r = counter
```

The capability's origin determines which memory it governs and which operations may invalidate it.

Capabilities may also be created for deterministic subregions, such as fields, collection elements, or slices.

```text
var col = [1, 2, 3, 4]
mut m = col
mut first = m[0]
```

Overlapping mutable capabilities are forbidden.

## 3.2. Provenance

Every capability tracks its origin and access rights. Pointers derived from a capability cannot bypass those restrictions.

A raw pointer cannot:

- Recover or reactivate an existing capability.
- Restore an invalidated capability.
- Acquire capability guarantees after its creation.
- Bypass the exclusivity of a `mut`.

A raw pointer stored inside a structure governed by `mut` remains a raw pointer. The parent capability does not automatically govern the memory reachable through that pointer.

# 4. Capability Invalidation

Capabilities are checked statically. When an operation invalidates a capability, that capability and pointers derived from it cannot be used again.

## 4.1. Invalidation Rules

| Operation on an origin | Effect |
|---|---|
| Read or copy | Invalidates previous `mut` capabilities |
| Write | Invalidates previous `ref` and `mut` capabilities |
| Move using `move=` | Invalidates previous capabilities and moves the origin |
| Create a `ref` | Invalidates previous `mut` capabilities |
| Create a `mut` | Invalidates previous `ref` and `mut` capabilities |
| Explicit `drop` | Removes the capability |
| End of scope | Automatically invalidates capabilities whose scope ends |

These rules apply to the relevant origin and its governed region. Fields may be treated as separate regions, while collection indexing and slicing follow the collection's invalidation rules.

## 4.2. Example

```text
var value = 10
ref r = value

mut m = value
// r is invalidated.

use(m)  // Valid while m remains valid.
use(r)  // Forbidden: r was invalidated.
```

Accessing the origin can itself invalidate active capabilities:

```text
var value = 10
mut m = value

use(value) // Invalidates m.
use(m)     // Forbidden.
```

The compiler must reject subsequent uses of invalidated capabilities.

## 4.3. Subregions and Collections

A capability for a subregion depends on its parent. Invalidating the parent invalidates its subordinate capabilities.

```text
var col = [1, 2, 3, 4]
mut m = col
mut slice = m[0..2]
mut element = slice[0]

use(col) // Invalidates m, slice, and element.
```

Mutable slices and indexed mutable capabilities must not overlap. References to elements of a mutable slice are permitted only when the slice and index satisfy Tolza's deterministic access rules.

For structures, fields can be accessed through subordinate capabilities:

```text
facet F {
  a: ssize = 0,
  b: bool = false
}

var f = F
mut m = f
mut m_a = m.a
ref r_b = m.b

use(f) // Invalidates the parent and its subordinate capabilities.
```

# 5. Capabilities in Function Parameters

Parameter modes express access rights and participate in static capability checking.

```text
fn inspect(ref value: i32) {
  // Shared read access.
}

fn modify(mut value: i32) {
  value += 1
}
```

These examples illustrate the parameter modes; the exact signature syntax must follow Tolza's parameter and function-return rules.

The compiler must track capabilities across function calls. Different parameter names do not imply independent memory regions, and aliasing must be considered unless the language guarantees otherwise.

## 5.1. Returning Capabilities

A function returning a `ref` or `mut` must declare which parameter origin the returned capability may derive from. This allows the compiler to determine which argument capabilities are revoked at the call site.

```text
fn return_mut(mut a: i32) -> mut'i32(a) {
  return a
}
```

When a capability is returned, the corresponding argument capability is revoked. If the return declaration permits multiple possible origins, all candidate argument capabilities must be treated according to the declared revocation rules.

Capability analysis is performed at compile time. Function signatures must expose the origin relationships required for this analysis.

# 6. Copy and Move Semantics

Copying a value does not automatically create new capability rights.

| Value | Copy or move behavior |
|---|---|
| Raw pointer | Copies the address; the target remains shared |
| `ref` | Copies the reference to the same region, subject to capability rules |
| Region governed by `mut` | Copying creates an independent copy of the governed region according to Tolza's copy semantics |
| Raw pointer inside a copied region | Copies the pointer value; does not clone its target |
| `uptr` | Ownership is transferred using `move=`; the previous position is invalidated |

Copying a `mut`-governed region does not recursively clone arbitrary memory reachable through raw pointers. Pointer members remain pointer values.

A move invalidates capabilities associated with the moved origin. Copying a pointer or retaining a derived address cannot restore those capabilities.

# 7. Raw Pointers and Capabilities

Pointers and capabilities serve different purposes:

- Use pointers for low-level memory manipulation and interoperability.
- Use `ref` for shared access with tracked guarantees.
- Use `mut` for exclusive mutable access to a governed region.

Raw pointers do not inherit capability guarantees and must not provide a route around capability invalidation. In particular, `mut` does not guarantee exclusive access to memory reached through raw pointer members.

# 8. Compiler Guarantees and LLVM

Capabilities are language-level guarantees. They may allow the compiler to generate more efficient code, but optimizations must reflect the actual guarantees established by Tolza.

LLVM's `noalias` attribute must not be emitted merely because a value is declared as `mut`. The compiler must establish that the relevant memory accesses satisfy LLVM's aliasing semantics over the applicable scope.

Likewise, two `ref` parameters may alias unless Tolza explicitly guarantees otherwise.

The compiler must account for capability origins, invalidation, governed regions, derived pointers, and raw pointer access paths before emitting aliasing attributes or metadata.

Incorrect aliasing guarantees can permit optimizations that change program behavior. LLVM metadata must therefore reflect Tolza's actual semantics.

# 9. Core Invariants

1. Pointers provide memory addresses; capabilities provide tracked access rights.
2. A `ref` or `mut` and its underlying pointer are created together.
3. Raw pointers cannot acquire, recover, or reactivate capability guarantees.
4. Derived pointers remain subject to their origin's restrictions.
5. Invalidated capabilities cannot be reused.
6. A `mut` governs only its specified region.
7. Raw pointer members do not inherit their parent's capability guarantees.
8. Overlapping mutable capabilities are forbidden.
9. Copying a pointer does not create an independent target or new capability rights.
10. Moves and function returns must respect capability invalidation rules.
11. LLVM aliasing attributes must be justified by the guarantees established by Tolza's compiler.

Together, these rules define how Tolza separates low-level memory manipulation from statically checked access control.