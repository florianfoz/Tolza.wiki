You can deallocate memory with the deletion operator `del` or `drop`

# 1. Automatic Deallocation

Memory allocated by a pointer creation is automatically deallocated when its declaration scope ends, unless the pointer is moved outside that scope.

An allocation is considered **escaped** only when its pointer is moved (`move=`) outside its declaration scope, for example into a global variable, function move argument or a function's return value. Copying a pointer does not constitute an escape.

```rust
fn example() {
  var p = new ptr'T()
  mut m = new ptr'T()
  // The allocation is deallocated when the scope ends.
  // del p
  // del m
}
```

An escaped allocation remains allocated beyond its original scope and must be deallocated according to its ownership and lifetime rules.

Moving a pointer outside its declaration scope does not extend the lifetime of the `ref`, `mut`, or origin from which it was derived. Such a move is forbidden if the pointer would outlive its origin.

# 2. Pointer Lifetimes

A pointer created from a `ref` or `mut` is bound to its declaration scope. If it is not moved outside that scope, the pointer is destroyed when the scope ends.

```rust
fn example() {
  var p = new ptr'T()
  mut m = p
  ref r = p
  // p and its capabilities are destroyed at scope exit.
  // del p
}
```

# 3. Capability Lifetimes

A `ref` or `mut` must never outlive its origin.

Its lifetime is strictly bounded by the lifetime of the memory region or value from which it was created. When the origin's lifetime ends, all capabilities derived from it become invalid.

This rule applies equally to stack-allocated and heap-allocated memory.

# 4. Escaped Pointers
**escaped from return**
```rust
fn make_pretty_ptr(ref some_data: T) {
  var p = new ptr'T(some_data)
  return p // pointer p escaped
}
```

**escaped from move**
fn add_room(mut house: House) {
  var p = new ptr'Room("Living Room")
  // signature add(move item: T)
  house.rooms.add(p) // pointer p escaped, p is moved 
}

# 5. Core Invariants

1. Non-escaped allocations are deallocated when their declaration scope ends.
2. An allocation escapes only when its pointer is moved outside its declaration scope.
3. Copying a pointer does not extend the allocation's lifetime or transfer ownership.
4. A pointer created from a `ref` or `mut` is destroyed at the end of its declaration scope unless moved outside it.
5. Moving a derived pointer cannot extend the lifetime of its origin or capability.
6. A `ref` or `mut` cannot outlive its origin.
7. Capabilities derived from an origin become invalid when that origin's lifetime ends.
8. An allocation must not be deallocated while a valid capability still depends on it.