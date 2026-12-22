An extension is a function callable by on any data with the same type extended.

To define a extension, use the keyword `extend` then function syntax with the type before the name use as a path access, the compiler will allow to call this function on any data with the same type

There is 3 differents extensions:
- `fn` extension for function call
- `op` for operation overloading
- `as` for cast operation

> all extensions are inside the namespace of the concerned type

**function extension EBNF**
```ebnf
fn_extension = "extend", type, "fn", name, "(", [mode, "self"], params, ")", ["->", type], [contract], codeblock ;
mode = "ref" | "mut" | "move";
```

**binary operator extension EBNF**
```ebnf
op_extension = "extend", type, "op", operation, "(ref self, ref other)", ["->", type], [contract], codeblock ;
```

**unary operator extension EBNF**
```ebnf
op_extension = "extend", type, "op", operation, "(", ("mut" | "ref"), "self)", ["->", type], [contract], codeblock ;
operation = "+", "-" ;
```

**if predicat operator extension EBNF**
```ebnf
op_extension = "extend", type, "if predicat(ref self) -> bool", [contract], codeblock ;
```

The extended operator `predicat` is a special unary operator to use types as boolean inside comparison expression.

**for operator extension EBNF**
```ebnf
next_extension = "extend", type, "for next(", next_node, "self, mut next_index: ssize) -> ?", next_mode, "'", Item_Type
next_mode = "mut" | "ref" ;
init_extension = "extend", type, "for init(", init_mode ,"self) -> ssize" ;
init_mode = "mut" | "ref" ;
```

- `mut self` permit to modify items
- `ref self` permit to read items
- `move` on item mode, will consume the item

**subscript operator extension EBNF**
```ebnf
op_extension = "extend", type, "op", subscript, "(ref self, ref", index_name, ":", index_type,")", ["->", type], [contract], codeblock ;
subscript = ["?"], "[]" ;
```

> If is a bounded subscript `?[]` the return type must be a optional `T?`

> For more information about `operators`, check [operators](Language-Operators)



**op `clone` extension EBNF**
```ebnf
del_extension = "extend", same_type, "op clone(ref self)", ["->", same_type], codeblock ; 
```

no contract function permitted for `clone` operator, a cloning must be certain.

> The `clone` extension is the user copy for the type. must returns the same type

**op `del` extension EBNF**
```ebnf
del_extension = "extend", type, "op del(move self)", codeblock ; 
```

no contract function permitted for `del` operator, a destructor must be certain.

> The `del` extension is the type default destructor. The instance will be invalidated.

**op `new` extension EBNF**
```ebnf
del_extension = "extend", SameType, "op new()", ["->", SameType], codeblock ; 
```

no contract function permitted for `new` operator, a constructor must be certain.

> The `new` extension is the type default constructor. The call need the memory operation `new Type()`.
e.g.
```rust
extend MyType new() -> MyType { 
  global_ty_counter += 1
  return MyType{.name = "INVALID"} 
}

var ty: MyType // default constructor `new` called: global_ty_counter incremented
```

**cast extension EBNF**
```ebnf
as_extension = "extend", type, "as", type, "(ref self)", [contract], codeblock ;
```

> Note: to use the targeted type instance, use the keyword `self`, the return is the targeted type.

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

# move function extension
to declare a movable function extension, define self parameter as `move self`.

**e.g.**
```rust
extend Tmp_Val fn exit(move self) {...}
```

> the call of a movable function invalidates the instance.

# operation extension
operation extension contains some axioms:
- a op extension is always a immutable operation (exception to affectation operation auto generated).
- a op extension must have theses parameters "ref self, ref other" (no other for unary op).
- a **binary artihmetical** op extension is always operates with the same type in both terms and his return.
- a **binary artihmetical** op extension is always doubled with the affectation operation (`+=, -=, ...`).
- a **cast** op extension is always a "from cast".
- a **del** and **move** extension always invalidate the origin.
- a **copy** op extension always override the default copy of the type.
- a **del** op extension always override the default destructor of the type.
- a **predicat** op extension always returns a bool.
- a **indexing**  op extension always returns a custom type.
- a **bounded indexing**  op extension always returns a optional custom type.
- a **slice** op extension always returns a `[T ; ..]` (slice) type (T is the custom type).
- a **bounded slice** op extension always returns a `[T ; ..]?` (optional slice) type (T is the custom type).
- a **slice bits** op extension always returns a byte type.

