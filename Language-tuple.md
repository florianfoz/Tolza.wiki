Tuples are defined around parentheses for type definition and instance:

**EBNF**
```ebnf
tuple = "(", (types | values), ")" ;
types = type, [",", type], [","] ;
values = expression, [",", expression], [","] ;
mode = "ref" | "mut" ;
```
e.g.
```rust
val my_tuple = (5, 1.0f, "test")
val explicit_tuple: (ssize, f32, str)
```

tuple cases:
| name | syntax | info
|-|-|-|
| tuple type | `(T, U, ...)` | |
| tuple instance | `(val1, val2, ...)` | |
| static access | `let first = a\members[0]` | |
| dynamic access | `let first = a\members[k]` | |
| unpack tuple from call | `mut [a, b, c] in name()` | |
| unpack tuple from variable | `mut [a, _, c] in var_tuple` | |

# Tuple Cast
There is no cast for tuples, but it's possible to create a pseudo casting with unpacking:
```rust
val my_tuple = (10, "test", 1.0f)
move [a, b, c] in my_tuple // my_tuple is invalidate (explicit move binding)
val my_new_tuple move= (c, b, a) // a, b, c are invalidate (explicit move affectation) 
```

> Note: here move is marked explicitly, but the language moves by default even if is marked `val`.