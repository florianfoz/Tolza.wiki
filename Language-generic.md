Use `gen` keyword to declare a generic type

Technically, generic restriction return true (valid type) or false (invalid type).

Generics are usable as typename or typeexpr.

**EBNF**
```ebnf
generic = "gen", name, "<", {typename, [",", typename]}, ">", "{"
  cond_list,
"}", [";"];
cond_list = gen_cond, {",", gen_cond}, [","]
```

Generics are usable on:
- functions
- parameters
- form
- rules
- facets
- views (for generic facets)
- type-alias


# Generics Conditions
Conditions are cumulatives (chain of `and`)

**EBNF**
```ebnf

gen_cond = typename, kind, filter ;
kind = "op" | "facet" | "view" | "rule" | "as" | "is";
filter = typename | type_expression ;
```

| filter kind | kind | syntax |
|-|-|-|
| operator filter | `op` | `T op *` |
| facet filter | `facet` | `T facet Position` |
| view filter | `view` | `T view Merchant` |
| rule filter | `rule` | `T rule Move` |
| cast filter | `cast to`<br> `cast from` | `T cast to i32` `T cast from i32` `T cast to U` (commutative : valid if at least one cast is compatible) |
| generic filter | `is` | `T is gen::base_of<CAnimal> \| ...` or `T is Integral \| Signed \| i128 \| ...` (first arg is left of `is`) can have alternative |

Named generic example: 
```rust
gen GMoveable<T> { 
  T facet FPosition,
  T use op +,
  T use op -,
} 

gen GVelocity_Applied<T> {
  T is GMoveable
  T facet FVelocity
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
fn add<T: is (i32 or i64) ; U: op +, is integral>(a: T, b: U) {
  return a + b
}
```

It's a very bad syntax in this context, 
use generic declaration instead:
```rust
gen GNumeric<T, U> {
  T is (i32 or i64),
  U op +,
  U is integral,
}

fn add<T: GNumeric>(a: T, b: T) {
  return a + b
}
```

use generic as typename is possible with the prefix type:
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

