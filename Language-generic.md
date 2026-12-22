Use `gen` keyword to declare a generic type

Technically, generic restriction return true (valid type) or false (invalid type).

Generics are usable as typename or type expression.

**EBNF**
```ebnf
generic = "gen", name, "<", {type, [",", type]}, ">", "{"
  type_expression,
"}", [";"] ;
type = typename | "const", constant, ":", constant_type ;
```

Generics are usable on:
- functions
- parameters
- form
- rules
- facets
- views (for generic facets)
- type-alias
- ...


# Type expression
Types are filtered according to a type expression (compile time conditional expression)

**EBNF**
```ebnf
type_expression = term, {(bin_op_bool, term)} ;
term = operator | subscript | subscript_bounded | ext_call | ext_static_call | rule_call | cast | nested | is;
operator = type, "op", operator ;
subscript = type, "op[](", mode, "self,", subscript_index_type, ")->", subscript_out_type ;
subscript_bounded = type, "op?[](", mode, "self,", subscript_index_type, ")->?", subscript_out_type ;
mode = "ref" | "mut" | "move" ;
subscript_index_type = type | range ;
subscript_out_type = type | slice ;
ext_call = type, ".", name, "(", [mode, "self"], parameters, ")->", ret_type ;
ext_static_call = type, "::", name, "(", parameters, ")->", ret_type ;
rule_call = type, "->", name, "(", [mode, "self"], parameters, ")->", ret_type ;
cast = type, "as", other_type ;
nested = type, as, typename ;
is = type, "is", ("enum" | "facet" | "form" | "fn" | typename | primitive);
```

| filter kind | kind | syntax | info |
|-|-|-|-|
| operator filter | have operator | `T op*` `T if predicat` `T for next` | note: only symbol needed because the language restrict extended operators terms on types.
| subscript operator index filter | have index operator | `T op[](ref self, T)->U` | or `mut self`
| subscript operator index bounded filter | have bounded index operator | `T op?[](ref self, T)->?U` | or `mut self`
| extension call filter | can call this extension | `T.get_all(mut self, params...)->U` |
| static extension call filter | can call this static extension | `T::Apply(params...)->U` |
| rule call filter | can call this rule | `T->ApplyAnyForm(mut self, params...)->U` |
| cast filter | can cast to other type or form/view have this facet | `T as s32` | commutative : valid if at least one cast is compatible |
| generic filter | type compatible with other generic filter | `gen::Clonable<T>` |
| is | type is from a language item type | `T is enum` | works on `enum` `union` `flag` `primitive` `form` `facet` `view`

Named generic example: 
```rust
gen GMoveable<T> { 
  T as FPosition and
  T op+ and
  T op-
} 

gen GVelocity_Applied<T> {
  GMoveable<T> and
  T as FVelocity
}
```

# Generic Usage
generic usage on functions/facet/form/lambda/union/enum

**EBNF**
```ebnf
generic = "<", args, ">";
args = arg, {";", arg} ;
arg = typename, ":", 
filters = filter, {",", filter} ; 
filter = kind, typeexpr ;
kind = "op" | "facet" | "view" | "rule" | "as" | "is";
```

**e.g.**
```rust
fn add<T, U: ((T is s32) or (T is s64)) and U op+ and Integral<U>>(a: T, b: U) {
  return a + b
}
```

It's a very bad syntax in this context, 
use generic declaration instead:
```rust
gen GNumeric<T, U> {
  (T is s32 or T is s64) and
  U op+ and
  Integral<U>
}

fn add<T: GNumeric>(a: T, b: T) {
  return a + b
}
```

use generic as typename is possible with the prefix `type`:
```rust
fn incr_print(a: type GNumeric, b: type GPrintable) {
  a += 1
  print("val: ${b}")
}
```

generic without condition is possible (not recommended)
```rust
facet items<T: type> { size: usize, value: T }
```

# Constant generic parameter
Generics are resolved at compilation time, because the language is statically typed.

`const` variables are also resolved at compilation time, then it's possible to use generic parameters to define a constant for types.

> Note: const generic parameter are not useful for functions, use constant parameter instead.

For more information about const parameter, check [Parameter](Language-Parameter)

Constant generic parameter is designed to define a specific information inside a type, then engage some conditions about the constant value for the type instantiation.

The type must be explicit

e.g.
```rust
gen GNonNullArray<T, const N: usize> {
  T is [type; N] and
  N > 0
}
```

> Note: `type` inside the array is a neutral placeholder to indicate any type possible, if an explicit type is specified, the compiler will check with the explicit type. 