# 1. Overview

Tolza uses a capability system to control memory access, track access rights, and prevent invalid aliasing.

A `ref` or `mut` is an implicit pointer with language-enforced access rights and tracked provenance. Capabilities apply equally to stack-allocated and heap-allocated memory.

The central principle is:

> A capability combines a pointer, access rights, and tracked provenance. These guarantees cannot be discarded and later recovered through a raw pointer.

The compiler enforces capability creation, derivation, invalidation, and use. These guarantees may also enable optimizations in generated code.

# 2. Capability Kinds

## 2.1. `ref` — Shared Reference

A `ref` provides shared access to a memory region without granting exclusive mutable access.

Multiple compatible `ref` capabilities may refer to the same region, provided no active capability rules are violated.

## 2.2. `mut` — Exclusive Mutable Reference

A `mut` grants exclusive mutable access to its governed memory region.

Creating a `mut` may invalidate incompatible capabilities, including existing `ref` capabilities. Its exclusivity applies only to the governed region, not automatically to memory reachable through raw pointer members.

## 2.3. Raw Pointers

A raw pointer provides no capability guarantees. It does not carry the access rights or tracked provenance of a `ref` or `mut`, and cannot recover, reactivate, or bypass a capability.

Although capabilities and raw pointers may share the same machine-level representation, their language semantics differ.

# 3. Capability Creation

## 3.1. Creating a Capability

A capability can be created for a valid memory region, whether stack-allocated or heap-allocated, or for a determinable value, such as a literal for `ref`.

**Variable example**

```text
var counter = 0
mut m = counter

m += 1

ref r = counter

print(r)
```

**Parameter example**

```text
fn add(mut a: ssize, ref b: ssize) {
  a + b
}

var out = 0

add(out, 1)
print(out) // 1
```

## 3.2. The Pointer Is Created with the Capability

The pointer underlying a capability must be created as part of its declaration. An independently created raw pointer cannot later be wrapped in a `ref` or `mut`.

This also allows capabilities to be created for explicit memory addresses, which can be useful in embedded systems.

**Illustrative examples**

```text
ref r = new ptr'T()
mut m = 0x1000 as! ptr'opaque
```

The capability's type is determined by the pointed-to type.

**Forbidden: creating the pointer first**

```text
var p = new ptr'T()

ref r = p  // Forbidden
mut m = p  // Forbidden
```

The restriction concerns the pointer's origin, not just its type. Capability creation must establish the required access rights and provenance from the start.

## 3.3. Creation Preconditions

Creating a capability must respect the capabilities already active for the affected region.

In particular, creating a `mut` requires exclusive access. Conflicting capabilities are invalidated according to Tolza's rules, and the compiler must reject operations that violate those guarantees.

# 4. Origin and Derived Pointers

Every capability tracks two properties:

- **Access rights:** which operations it permits.
- **Provenance:** the origin governing the capability and its derived accesses.

A pointer derived from a `ref` or `mut` remains subject to its origin's restrictions. Derivation does not grant independent access rights or allow the pointer to bypass invalidation.

A capability cannot be reconstructed from a raw pointer after its guarantees have been lost. Converting a capability into an unrestricted raw pointer is forbidden if it would allow those guarantees to be bypassed.

# 5. Invalidation

Invalidation prevents further use of a capability whose access rights are no longer valid.

## 5.1. Invalidation Rules

The following rules apply to capabilities sharing the same origin:

- Creating a `mut` invalidates other `ref` and `mut` capabilities on that origin.
- Creating a `ref` invalidates other `mut` capabilities on that origin.
- Creating a `mut` directly from a `ref` is forbidden.
- Creating a `ref` or `mut` for a part of a `mut` is allowed. The resulting capability is subordinate to the parent.
- Invalidating a parent `mut` also invalidates its subordinate capabilities.
- Using the origin invalidates other `ref` and `mut` capabilities associated with that origin.

**Example**

```text
var v = 10
ref r = v

mut m = v
// r is invalidated.

use(m)  // Valid while m remains valid.
use(r)  // Forbidden: r is invalidated.
use(v)  // Invalidates m and other capabilities on v.
```

Invalidation is a semantic restriction, not merely a change in variable type. Copying a pointer derived from an invalidated capability does not restore its validity.

## 5.2. Subordinate Capabilities

A capability created for part of a governed region depends on its parent. Invalidating the parent invalidates its subordinate capabilities.

**Collection example**

```text
var col = [1, 2, 3, 4]
mut m = col
mut m_end = m[3]
mut m_start = m[0] // Forbidden: conflicting mutable access.

use(col) // Invalidates m and its subordinate capabilities.
```

**Structure example**

```text
facet F {
  a: ssize = 0,
  b: bool = false
}

var f = F
mut m = f
mut m_a = m.a
ref r_b = m.b

use(f) // Invalidates m, m_a, and r_b.
```

# 6. Raw Pointer Interaction

Raw pointers do not participate in the capability system in the same way as `ref` and `mut`.

- **No recovery:** a raw pointer cannot recover or reactivate an existing capability.
- **No retroactive wrapping:** a raw pointer created independently cannot later become a `ref` or `mut`.
- **No escape through derivation:** pointers derived from capabilities cannot bypass their origin's restrictions.
- **No implicit inheritance:** a raw pointer stored inside a structure governed by `mut` remains raw.

A `mut` guarantees exclusive access only to its governed region. It does not automatically extend that guarantee to allocations reachable through raw pointer members.

# 7. Copy Semantics

Copying a value does not automatically create new capability rights. The result depends on the kind of value and the region governed by the capability.

| Value | Copy behavior | Target memory |
|---|---|---|
| Raw pointer | Shallow copy of the address | Shared target |
| `ref` | Shallow copy of the reference | Shared referenced region |
| `mut`-governed region | Independent copy of the governed region | Separate region |
| Raw pointer inside `mut` | Shallow copy of the pointer value | Target remains shared |

Copying a raw pointer does not create a capability. Copying a `ref` preserves its shared-reference semantics.

Copying a region governed by `mut` creates an independent copy of that region according to Tolza's copy semantics. This does not recursively clone arbitrary memory reachable through raw pointers: raw pointer members are copied as addresses, and their targets remain shared.

The language specification must distinguish copying a value, copying a capability, and creating a new capability.

# 8. Parameters and Variable Bindings

Function parameters and variable bindings must follow the same capability rules. Each declaration must define how access rights and provenance are established, preserved, transferred, or invalidated.

## 8.1. Parameters

Parameter modes express the intended access rights.

**Conceptual examples, not necessarily Tolza's exact syntax**

```text
fn inspect(ref value: T)
fn modify(mut value: T)
```

The compiler must enforce capability rules across function calls. Different parameter names do not imply independent memory regions: two parameters may alias unless the language guarantees otherwise.

## 8.2. Variable Bindings

Bindings of `ref` and `mut` must preserve their capability guarantees. Rebinding, copying, deriving, or invalidating a capability must not silently discard its provenance or introduce an unrestricted access path.

# 9. Aliasing Guarantees

Aliasing occurs when multiple pointers or references can access the same memory location.

- **`ref`:** compatible shared references may alias, provided they do not conflict with an active exclusive capability.
- **`mut`:** requires exclusive mutable access to its governed region. Conflicting capabilities must be invalidated or rejected according to the rules above.
- **Raw pointers:** provide no aliasing guarantees and must not be allowed to bypass capability restrictions.

These guarantees apply only to the region governed by a capability, not automatically to all memory reachable through raw pointers.

# 10. LLVM Code Generation

Tolza capabilities and raw pointers may use the same LLVM pointer representation. Their semantic distinction is enforced by the Tolza compiler.

The compiler may use capability guarantees to optimize generated LLVM IR, but it must not assume stronger guarantees than the language provides.

## 10.1. The `noalias` Attribute

LLVM's `noalias` attribute communicates specific non-aliasing guarantees to optimization passes.

It must not be emitted solely because a source-level value is `mut`. The compiler must prove that the relevant memory accesses satisfy LLVM's `noalias` semantics for the applicable scope.

Likewise, two `ref` parameters may alias unless Tolza explicitly guarantees otherwise.

Before emitting aliasing attributes or metadata, the compiler must account for:

- Active capabilities and their provenance.
- The memory regions governed by each capability.
- Capability creation and invalidation.
- Derived pointers and raw pointer members.
- The guarantees of function parameter modes.

## 10.2. Correctness Before Optimization

Capability checks are language-level guarantees, not replacements for LLVM's aliasing rules.

Incorrectly asserting `noalias` may permit optimizations that change program behavior. Generated IR must reflect the guarantees established by Tolza, not assumptions made for convenience.

# 11. Required Invariants

A correct implementation must preserve these invariants:

1. A `ref` or `mut` is a pointer with tracked access rights and provenance.
2. The pointer and its capability are created together.
3. An independently created raw pointer cannot later be wrapped in a `ref` or `mut`.
4. Raw pointers cannot recover, reactivate, or bypass capabilities.
5. Derived pointers remain subject to their origin's restrictions.
6. Invalidated capabilities and pointers derived from them cannot restore access.
7. A `mut` governs only its specified memory region.
8. Raw pointer members do not inherit the guarantees of their enclosing capability.
9. Copying a pointer does not create new memory regions or capability rights.
10. LLVM aliasing attributes must be justified by Tolza's actual guarantees.

These invariants define the contract between Tolza's capability system, compiler analysis, and LLVM code generation.