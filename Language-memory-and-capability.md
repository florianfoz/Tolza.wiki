# 1. Overview

Tolza provides two complementary mechanisms for memory access:

- **Pointers** provide low-level memory addressing, including heap allocations, pointer arithmetic, and interoperability with external code. They are unsafe by nature.
- **Capabilities** provide statically checked access rights to values and memory regions, controlling shared read access and exclusive read/write access.

Tolza does not require a garbage collector. Ownership, memory addressing, and access control are separate concerns.

A capability is implemented by an implicit pointer that is hidden from the user: programs use the capability directly and never see or manipulate that pointer. A raw pointer is an explicit address and lives outside the capability system.

The language distinguishes three fundamental concepts:

- **Ownership:** responsibility for a value's lifetime and destruction.
- **Access rights:** which operations are permitted on a value or memory region.
- **Origin and provenance:** the origin of a capability is the value it derives from, and the provenance of a pointer is the allocation information its address carries. Both constrain the accesses that can be derived from them.

A `ref` capability provides shared, read-only access. A `mut` capability provides exclusive read/write access. Neither implies ownership of the underlying value.

The compiler enforces capability rules statically. Conflicting capabilities are invalidated at use (see section 3.5).

## 1.1. Terminology

| Term | Meaning |
| --- | --- |
| capability | A compiler-tracked right to access a value or region, held through a hidden implicit pointer |
| access mode | `ref` or `mut` |
| `ref` | Read-only (shared) capability |
| `mut` | Read/write (exclusive) capability |
| origin | The value or capability from which a capability is derived |
| derived capability | A capability created from another capability, its parent |
| projection | A derived capability over a field or a constant-index element |
| transient capability | The capability a parameter receives for the duration of a call |
| held capability | A capability stored in a variable or a field |
| origin clause | The `(a)` in `-> s32(a)`: the result is derived from parameter `a` |
| live range | The span from a capability's creation to its last use |
| active, suspended, invalidated | The states of a capability (see section 3.6) |
| conflicting access | An access that cannot coexist with an active capability |
| forging | Treating a raw pointer as a capability with `as!` (see section 9.2) |

# 2. Pointers

Pointers provide direct memory addressing and support low-level operations that are not available through capabilities. Raw pointers are unsafe by nature: the compiler cannot guarantee the validity of their accesses, and they are incompatible with capabilities.

**EBNF**

```
pointer = "ptr", "'", type ;
```

A pointer does not grant the access guarantees of a `ref` or `mut` capability. Its validity depends on the allocation, provenance, alignment, and other applicable memory rules.

## 2.1. Opaque pointer

An opaque pointer `ptr'opaque` is an untyped memory address, suitable for low-level operations and C interoperability (`ptr'opaque` <=> `void*`).

## 2.2. Heap allocation

To allocate a value on the heap and get a pointer to the start of the allocated memory region, use the `new` operator.

**EBNF**

```
new_ptr = "new", "ptr", "'", type, "()" ;
```

**e.g.**

```
var monument = new ptr'Monument()
```

A pointer created with `new` is destroyed automatically when its declaration scope ends, unless it has escaped. A pointer has escaped when it is copied, through a call or into a variable, outside the scope where it was created. An escaped pointer is not destroyed automatically.

> For more information about deallocation and lifetimes, see [Language memory deallocation and lifetimes](https://github.com/florianfoz/Tolza/wiki/Language-memory-deallocation-and-lifetimes).

Raw pointers can also be obtained from existing variables (not recommended):

```
var a: s32 = 100
var p: ptr's32 = addr'a
var b: s32 = val'p
```

Here, `p` stores an address associated with `a`. Reading through `p` does not create a capability and does not establish shared or exclusive access rights.

A raw pointer cannot become a `ref` or `mut` capability merely because its address appears valid. Only an explicit forging cast can treat it as one, without guarantees (see section 9.2).

## 2.3. Pointer operations

Pointer operations are explicit calls rather than ordinary operators such as `+` or `-`.

| Operation | Syntax | Result |
| --- | --- | --- |
| Index offset | `p\at(i)` | `ptr'T` |
| Read pointed value | `p\val` | `T` |
| Get size | `p\size` | `usize`, where applicable to fat pointers |
| Move pointer position | `p\offset(i)` | `ptr'T` |
| Pointer difference | `p1\diff(p2)` | `ptrdiff` |

> The `\` operator is a reflection operator. For more information, see [reflection](https://github.com/florianfoz/Tolza/wiki/Language-reflection).

The compiler cannot guarantee that these operations produce valid addresses, nor that accesses through their results are valid. Pointer arithmetic does not itself establish that the resulting address can be dereferenced.

## 2.4. Raw pointer guarantees

Raw pointers do not inherit capability guarantees. A raw pointer:

- Does not grant shared or exclusive capability rights.
- Cannot recover an invalidated capability.
- Cannot restore a suspended capability.
- Cannot acquire capability guarantees merely by pointing into a governed region.
- Does not inherit the access restrictions of a containing type.
- Does not become valid through pointer arithmetic alone.

Copying a raw pointer copies its address and applicable provenance. It does not copy the target or create an independent allocation.

Raw pointers may alias other pointers and capabilities. The compiler must not assume that an arbitrary raw pointer access preserves the exclusivity of an active `mut` capability.

# 3. Capabilities

Capabilities provide controlled access to an existing value or memory region.

> Tips: if you are new, consider a capability as an access authorization (read, write) that is invalidated by the next conflicting use, or that can produce sub-authorizations (derived capabilities).

> Tips: if you come from Rust, a `ref` plays the role of `&T` and a `mut` the role of `&mut T`, but there are no lifetime parameters: the compiler tracks origins and live ranges.

> Tips: if you come from C/C++, consider capabilities as special pointers with access and aliasing protection.

Tolza defines two capability modes:

| Capability | Access rights |
| --- | --- |
| `ref` | Shared read access |
| `mut` | Exclusive read/write access |

## 3.1. Capability sites

A capability can appear in four places: as an initializer, as a parameter, as a field, and as a type qualifier.

**EBNF**

```
capability_init = mode, name, "=", expression ;
capability_type = mode, "'", type ;
mode = "ref" | "mut" ;
```

**e.g.**

```
ref r = counter                       // initializer
fn show(ref value: s32) { }           // parameter
facet Follower { target: ref'Unit }   // field
var item: mut'Item = items[0]         // type qualifier
```

A capability records its origin, governed region, access rights, and live range. A capability does not necessarily own what it governs: its validity depends on the continued validity of the underlying value and on the rules governing its origin.

## 3.2. Read-only capabilities (`ref`)

A `ref` capability provides read-only access to its governed region. Several `ref` capabilities may coexist over the same region.

```
var counter = 10

ref first = counter
ref second = counter

print(first)
print(second)   // both are valid: shared access is compatible

mut m = counter // creating m invalidates first and second
m += 1
print(first)    // error: first is invalidated
```

Shared access does not permit mutation through either capability.

## 3.3. Read/write capabilities (`mut`)

A `mut` capability provides exclusive read/write access to its governed region.

```
var counter = 0

mut m = counter
m += 1
m += 1
```

A `mut` capability cannot coexist with another usable capability that grants conflicting access to an overlapping region. The exclusivity applies to the region governed by the capability, not automatically to every allocation reachable from that region.

## 3.4. Write restriction (`!`)

The write restriction `!` forbids writing through a type. It does not change the nature of the type, so it applies to an owned type as well as to a capability: a `mut` capability to a write-restricted type can read but not write.

- `!` is a semantic control flag. It does not change the representation of the type.
- Adding `!` is implicit, for any type and qualification. It only removes rights, so it is a safe conversion. Every other type cast in Tolza is explicit, and removing `!` is never implicit.
- `!` is not revocable. Unlike a capability, it is never suspended or invalidated: it holds as long as the type does.

```
fn get_item(mut items: ![Item; _], ref name: str) -> Item(items)?
```

- `items` is passed with `mut` access, but its type is write-restricted: the list itself cannot be modified (size, capacity), while its `Item` elements stay modifiable through the `mut` access.
- The result is an optional `Item` derived from `items` (origin clause).

**Why not `ref'[Item; _]`?** A `ref` list would make every element read-only, and a `ref` capability cannot derive a `mut` capability (see section 4.2).

## 3.5. Capability creation and invalidation at use

A capability is created by an initializer, by passing an argument to a parameter, or by deriving it from another capability. Creation establishes its access rights and its relationship to the underlying value.

Invalidation happens at use. When a new capability is created, or when the origin is accessed directly, the compiler invalidates the conflicting capabilities at that point. An invalidated capability can no longer be used. A capability whose last use has passed is simply over: nothing needs to be invalidated.

```
var counter = 0
mut m = counter
m += 1

use(counter)   // direct access to the origin: m is invalidated
use(m)         // error: m is invalidated and cannot be resumed
```

## 3.6. Capability states and validity

A capability is in one of three states:

- **Active:** it can be used.
- **Suspended:** a parent capability while one of its derived capabilities is in use. Using the parent again resumes it and invalidates the derived capability.
- **Invalidated:** it can never be used or resumed again. Any later use is a compile error.

A capability is usable only when three conditions hold:

1. **Value validity:** the underlying value or allocation is alive.
2. **Access validity:** its access rights are currently available.
3. **Origin validity:** it has not been invalidated by a conflicting use, a move, a destruction, or another operation that invalidates its origin.

# 4. Derived capabilities

A capability can produce derived capabilities for deterministic subregions of its governed region, such as type fields, array elements, collection elements, slices, and other explicitly defined subregions. A derived capability over a field or a constant-index element is a projection.

A derived capability records its parent and is constrained by the parent's region and live range.

## 4.1. Derivation

```
var col = [1, 2, 3, 4]

mut m = col
mut first = m[0]
```

Here, `m` governs the collection, while `first` governs the first element. `first` does not establish an independent right to access the element outside the parent's authority.

Deriving a `mut` capability suspends the parent's access to the overlapping region while the derived capability is in use. The parent remains valid: using it again resumes it and invalidates the derived capability.

## 4.2. Allowed derived modes

| Parent | Derived | Allowed |
| --- | --- | --- |
| `mut` | `mut` | Yes, subject to exclusivity |
| `mut` | `ref` | Yes, the parent is suspended while the derived capability is in use |
| `ref` | `mut` | No |
| `ref` | `ref` | Yes |

The table describes derived capabilities. It does not authorize independent overlapping `mut` capabilities.

## 4.3. Deriving from a whole capability

A derived capability can also be created from a whole capability, for a limited use.

```
var value = 10

mut parent = value
mut child = parent   // parent is suspended while child is in use

use(child)
use(parent)          // child is invalidated, parent is active again
```

The semantics are:

1. `parent` grants exclusive access to the value.
2. `child` receives subordinate access, and `parent` is suspended.
3. Using `parent` again invalidates `child`, which cannot be used afterwards.
4. `parent` regains its access, provided it remains valid.

A derived capability is not an independent duplicate of the parent's mutable rights. Parent and child may have the same mode while having different origins and access constraints.

## 4.4. Ending a derived capability

A derived capability ends after its last use. The compiler infers it from the last relevant use, subject to control flow, escape analysis, and live range constraints.

An explicit scope can also delimit a derived capability:

```
var value = 10
mut parent = value

{
    mut child = parent
    child += 1
}

parent += 1   // child has ended
```

The syntax above illustrates the intended semantics. The implementation must distinguish a derivation from a move or an independent copy. A parent must not be permanently invalidated merely because a capability was derived from it.

## 4.5. Parent and child invalidation

- Once the last use of a derived capability has passed, the parent's access is available again when no other conflict remains.
- Using the parent invalidates its derived capabilities that conflict with that use.
- Invalidating a parent invalidates its derived capabilities.
- A derived capability cannot outlive the value or origin on which it depends.
- A derived capability cannot expand its access rights beyond those of its parent.

These rules separate temporary suspension from permanent invalidation.

## 4.6. Disjoint subregions

Capabilities may coexist over distinct, non-overlapping subregions. The compiler can verify disjointness for the fields of a type and for constant indices.

```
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

Because `x` and `y` occupy disjoint regions, both `mut` capabilities may be active at the same time.

Constant indices allow the same verification:

```
var col = [1, 2, 3, 4]
mut m = col

mut first = m[0]
mut second = m[1]   // constant indices: distinct elements, both capabilities stay active
```

A dynamic index does not let the compiler establish that two elements are distinct. The compiler then treats the regions as overlapping:

```
mut a = m[i]
mut b = m[j]   // dynamic indices: b invalidates a

use(b)
use(a)         // error: a is invalidated
```

The compiler must reject, or safely handle, every case where overlapping `mut` regions cannot be ruled out.

# 5. Capability origin

Every capability tracks its origin and the region over which it grants access. Derived capabilities inherit the applicable constraints of their origin, and deriving a capability never creates authority beyond that of its parent.

The origin lets the compiler reason about:

- The underlying value or allocation.
- The governed memory region.
- The parent/child relationship between capabilities.
- The validity and live range of derived capabilities.
- Whether two capabilities overlap.
- Whether an access conflicts with an active capability.

Raw pointers and capabilities follow different access rules. Pointer provenance alone does not grant capability rights. A raw pointer derived from a capability does not keep the capability's guarantees, and the existence of a raw pointer does not allow the compiler to assume that the referenced memory is independent of active capabilities.

# 6. Capability invalidation

Invalidation permanently removes the right to use a capability. It differs from suspension, which keeps the capability for later use.

## 6.1. Invalidation rules

| Operation | Effect |
| --- | --- |
| Read through a compatible `ref` | Preserves compatible capabilities |
| Read through an active `mut` | Permitted while exclusive access is maintained |
| Write through an active `mut` | Preserves that capability if its origin remains valid |
| Create a capability over a region already governed by another capability | Invalidates the conflicting capabilities |
| Derive a capability | Suspends the parent over the overlapping region |
| Use a parent capability | Invalidates its conflicting derived capabilities and resumes the parent |
| Last use of a derived capability | Parent access is available again when permitted |
| Access the origin directly | Invalidates the conflicting capabilities (see section 6.2) |
| Move an origin using `move=` | Invalidates capabilities dependent on the moved origin |
| Destroy an allocation or end its lifetime | Invalidates capabilities into that allocation |
| Explicitly drop a capability | Ends that capability's availability |
| End a scope | Ends capabilities limited to that scope |
| Invalidate a parent capability | Invalidates its derived capabilities |

These rules apply to the relevant origin and governed region. Independent fields are distinct regions when the compiler can establish that they do not overlap.

## 6.2. Direct access to an origin

A direct access to a source variable conflicts with the capabilities currently governing its memory: reading the origin conflicts with an active `mut` only, while writing to it conflicts with every active capability. The compiler invalidates the conflicting capabilities at that access, and they cannot be used afterwards.

```
var value = 10
mut m = value

use(value)   // direct access: m is invalidated
use(m)       // error: m is invalidated
```

A capability whose last use comes before the conflicting access is unaffected. When no conflicting capability remains active, the source is fully accessible again, provided the underlying value is still alive.

### 6.3. Collection and subregion invalidation

A derived capability depends on the validity of its parent and on the continued existence of its governed region.

```
var col = [1, 2, 3, 4]

mut m = col
mut slice = m[0..2]
mut element = slice[0]
```

If an operation permanently invalidates the origin of `m`, the dependent capabilities `slice` and `element` are invalidated as well.

Operations that may relocate collection storage, such as reallocation, count as direct writes to the origin: they invalidate the outstanding capabilities into that storage.

# 7. Function parameters and capabilities

Parameter modes express access rights and take part in static capability checking. A `ref` parameter receives a transient read-only capability, and a `mut` parameter receives a transient read/write capability, both for the duration of the call.

```
fn inspect(ref value: s32) {
    // Shared read access.
}

fn modify(mut value: s32) {
    value += 1
}
```

Passing a capability to a function must not silently create an independent conflicting capability.

## 7.1. Derivation at function calls

A function call receives a transient capability derived from an existing capability.

```
var counter = 10
mut m = counter

modify(m)
modify(m)

use(m)
```

The behavior is:

1. Each call receives temporary mutable access derived from `m`.
2. The function may modify the governed value within its access rights.
3. The transient capability ends with the call.
4. The caller's capability is usable again if it remains valid.

This lets capabilities compose through functions without transferring ownership. The exact parameter syntax and inference rules must distinguish a derivation from a move or an independent copy of a capability.

## 7.2. Aliasing across parameters

Different parameter names do not imply different memory regions.

```
fn process(mut a: s32, mut b: s32) {
    // The compiler must establish that the accesses are compatible.
}
```

The compiler must reject calls that would give conflicting mutable access to overlapping regions. Two `ref` parameters may refer to the same region. Function signatures must expose the origin and region relationships needed for static checking.

## 7.3. Returning capabilities

A function returning a capability declares, in an origin clause, the parameter from which the result is derived.

```
fn return_mut(mut a: s32) -> s32(a) {
    return a
}
```

`-> s32(a)` means that the result is a capability derived from the parameter `a`.

The compiler must ensure that the returned capability does not outlive its origin and that the return leaves no conflicting capability active. If several origins are possible, the signature must declare the permitted origin relationships precisely enough for the compiler to enforce live range and aliasing constraints.

# 8. Ownership, copy, and move semantics

Ownership and capability rights are separate concepts. Copying a value does not duplicate capability rights. Moving a value transfers ownership according to the type's rules and invalidates the capabilities that depend on the moved origin.

### 8.1. Copying values and capabilities

| Object | Copy semantics |
| --- | --- |
| Copyable scalar value | Creates an independent value |
| Raw pointer | Copies the address and applicable provenance |
| `ref` capability | May create another shared capability when the capability rules permit |
| `mut` capability | Cannot be duplicated as an independent mutable capability |
| Value reached through `mut` | May be copied into an independent value if its type supports copying |

Copying the value behind a `mut` capability is distinct from copying the capability itself. Copying an integer into a new variable creates a separate integer. It does not create another `mut` capability into the original.

## 8.2. Moving values

```
var source = SomeValue
var destination = move=source
```

After the move, the source cannot be used as though it still owned the moved value. Capabilities that depend on the moved origin are invalidated, unless the language defines a specific transfer of those capabilities as part of the move.

Copying a raw pointer or keeping an address does not restore capabilities invalidated by the move.

## 8.3. Types containing capabilities

Tolza has no `struct`. The fields of types (facet, enum, form, union, gen, generic\_args) can directly define the nature of the access: either a plain value or a capability.

- A `ref` field may be copied when the capability rules permit it.
- A `mut` field must not be duplicated in a way that creates independent conflicting mutable access.
- A raw pointer field copies its address, not the pointed-to value.

A type's copy or clone behavior must not implicitly create new access rights to an existing memory region.

# 9. Raw pointers and capability safety

## 9.1. Raw pointers are unsafe by nature

The language considers any use of a raw pointer unsafe by nature, and raw pointers are not compatible with capabilities. The compiler does not track them: a raw read or write can reach memory governed by an active capability without going through it, and keeping that access correct is the programmer's responsibility.

```
var value = 10
mut m = value

var p = addr'value   // a raw pointer to memory governed by m
```

A raw pointer is never automatically safe merely because it was obtained from a valid variable.

## 9.2. Forging a capability

Only an explicit reinterpret cast, `as!`, can treat a raw pointer as a capability. The result is a forged capability: the compiler records its mode, but it can no longer guarantee the validity, origin, or exclusivity of that capability. Use it with care.

```
var p = addr'value
mut m = p as! mut's32   // illustrative: m is a forged capability
```

## 9.3. Raw pointer members

A raw pointer stored inside a type governed by `mut` remains a raw pointer. The containing capability governs the type's own region, not the allocation reachable through the pointer.

```
facet Node {
    value: s32 = 0,
    next: ptr'Node
}
```

A `mut` capability over a `Node` governs the region containing its fields, subject to the language's layout and subregion rules. It does not grant exclusive access to the node referenced by `next`. Any dereference of `next` must independently satisfy pointer validity requirements.

# 10. Compiler guarantees and LLVM

Capabilities are language-level guarantees. The compiler may use established access restrictions to generate efficient code, but optimization assumptions must reflect the actual semantics of Tolza.

LLVM's `noalias` attribute must not be emitted merely because a parameter is declared `mut`. Before emitting aliasing attributes or metadata, the compiler must establish that the relevant memory accesses satisfy LLVM's aliasing requirements for the applicable scope and duration.

The compiler must account for:

- Capability origins and governed regions.
- Parent/child relationships and derivations.
- The live range of exclusive access.
- Accesses through derived pointers.
- Raw pointer reads and writes, and forged capabilities.
- Aliasing between function arguments.
- Moves, returned capabilities, and invalidated origins.
- External functions.

Two `ref` parameters may alias unless Tolza explicitly guarantees otherwise. Two `mut` parameters must not be assumed disjoint unless the compiler can establish that their governed regions do not overlap and that the guarantee holds for the relevant accesses.

Because the compiler cannot guarantee the validity of raw pointer accesses or pointer arithmetic, it must not emit metadata that asserts those guarantees. If the compiler cannot prove the required conditions, it must not emit metadata that asserts stronger guarantees. Incorrect aliasing metadata may let LLVM generate code that differs from the behavior the source language requires.

# 11. Core invariants

1. Pointers provide memory addressing; capabilities provide tracked access rights.
2. Ownership, origin, and access rights are distinct concepts.
3. A `ref` capability provides shared read access to its governed region.
4. A `mut` capability provides exclusive read/write access to its governed region.
5. Conflicting capabilities are invalidated at use: creating a capability or accessing the origin invalidates the conflicting ones, and an invalidated capability can never be used again.
6. A derivation creates subordinate access, not an independent duplicate of mutable rights.
7. A parent capability is suspended while a derived capability is in use, and using the parent invalidates its derived capabilities.
8. The last use of a derived capability ends it, and the parent's access is available again when its origin remains valid.
9. Invalidating a parent invalidates its derived capabilities.
10. A capability cannot outlive the value or allocation on which it depends.
11. Raw pointers are unsafe by nature and incompatible with capabilities; they cannot acquire, recover, or reactivate capability guarantees, and only `as!` can forge a capability, without guarantees.
12. Copying a pointer does not create an independent target or additional capability rights.
13. Moving a value must respect ownership and capability invalidation rules.
14. Function calls and returns preserve the declared origin and access constraints.
15. The write restriction `!` is a flag: it can be added implicitly, is never removed implicitly, and is not revocable.
16. The compiler never assumes a guarantee it cannot establish, and LLVM aliasing attributes and metadata are justified only by guarantees actually established.

Together, these invariants define Tolza's separation between low-level memory addressing and statically checked access control. The model permits low-level programming while keeping ordinary access rights explicit and amenable to static verification.

