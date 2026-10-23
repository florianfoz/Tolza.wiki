An extension is a function callable by on any data with the same type extended.

To define a extension, use the keyword `extend` then function syntax with the type before the name use as a path access, the compiler will allow to call this function on any data with the same type

There is 3 differents extensions:
- `fn` extension for function call
- `op` for operation overloading
- `as` for cast operation

> all extensions are inside the namespace of the concerned type

**function extension EBNF**
```ebnf
fn_extension = "extend", type, "fn", name, "(", [mode, "self"], params, ")", ["->", type], codeblock ;
mode = "ref" | "mut";
```

**operator extension EBNF**
```ebnf
op_extension = "extend", type, "op", (operation | indexer), ["->", type], codeblock ;
indexer = ["?" | "~"], "[", (idx_name, ":", "usize") | (start_name, "..", end_name), "]";
```

> For more information about `operators`, check (operators)[Language-operators]

**cast extension EBNF**
```ebnf
as_extension = "extend", type, "as", type, codeblock ;
```

> Note: to use the targered type instance, use the keyword `self`

# static function extension
to declare a static function extension, do not define the self parameter.

**e.g.**
```rust
extend ssize fn rand(ref seed: ssize) -> ssize {
  return C::srand(seed)
}

val my_rand = ssize::rand(10) ;
```

# immutable function extension
to declare a immutable function extension, define self parameter as `ref self`.

**e.g.**
```rust
extend fsize fn is_NaN(ref self) -> bool {
  return C::isnan(self)
}

val my_f = 10f
print("is valid: ${my_f.is_NaN()}") // valid immutable call on immutable value
```

# mutable function extension
to declare a mutable function extension, define self parameter as `mut self`.

**e.g.**
```rust
extend ssize fn opposite(mut self) -> self {
  return -self
}
```

# operation extension
operation extension contains some axioms:
- a op extension is always a immutable operation (exception to affectation operation).
- a op extension always reference a "self" term (left term if binary).
- a op extension always reference a "other" term (right term if binary).
- a **binary artihmetical** op extension is always operates with the same type in both terms and his return.
- a **binary artihmetical** op extension is always doubled with the affectation operation (`+=, -=, ...`).
- a **cast** op extension is always a "from cast".
- a **del** and **move** op extension always invalidate the origin.
- a **copy** op extension always override the default copy of the type.
- a **predicat** op extension always returns a bool.
- a **indexing**  op extension always returns a custom type.
- a **bounded indexing**  op extension always returns a optional custom type.
- a **slice** op extension always returns a `[T ; ..]` (slice) type (T is the custom type).
- a **bounded slice** op extension always returns a `[T ; ..]?` (optional slice) type (T is the custom type).
- a **slice bits** op extension always returns a byte type.

