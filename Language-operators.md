# Memory

| memory | syntax | info |
|-|-|-|
| move           | `move=`, complex type default: `=` | assignation by move semantic
| move expression           | `move'` (for binding and call args) | move semantic
| copy           | `copy=`, primitive default: `=` | assignation by copy method
| copy expression | `val'` (for binding and call args) | copy method
| ref expression | `ref'` | ref access (for binding and call args)
| mut expression | `mut'` | mut access (for binding and call args)
| drop           | `drop my_var` | free pointer (and invalidate), or invalidate `ref`/`mut` or variable, not recommended.
| new            | `new expr` | new instance, allocate memory on heap,
| delete         | `del my_ptr` | free pointer (and invalidate), or invalidate `ref`/`mut` or variable, not recommended.
| val of ptr     | `val'my_ptr` | get pointer value (return always optional -> None if ptr is None)
| address of     | `addr'my_val` | get the memory address of value -> returns raw ptr'T of val type| 

> For more information about `memory`, check [memory and capabilities](Language-memory-and-capabilities)

# Arithmetic

| arithmetic | syntax | info |
|-|-|-|
| add            | `+`          | |
| subtract       | `-`          | |
| multiply       | `*`          | |
| matrix multiplication | `@` | only on matrices |
| divide         | `/`          | result always f32/f64   |
| remain         | `%r`      | remainder singed with dividend |
| modulo         | `%m`      | euclidian remainder (modulo not negative if divisor>0) |
| quotient       | `%q`      | euclidian quotient      |
| power          | `**`         |                         |

# Comparison

| comparison | syntax | info |
|-|-|-|
| greater        | `>`          |                         |
| lower          | `<`          |                         |
| greater equal  | `>=`         |                         |
| lower equal    | `<=`         |                         |
| equal          | `==`         |                         |
| equal strictly | `===`        | for string and float    |
| not equal      | `!=`         |                         |
| not eq strictly| `!==`        | for string and float    |

# Logical

| logical | bitwise | syntax | syntax bitwise |
|-|-|-|-|
| and   | and.b   |`and`  | `b.and`  |
| nand  | nand.b  |`nand` `!and` | `b.nand` `!b.and` |
| or    | or.b    |`or`   | `b.or`   |
| xor   | xor.b   |`xor`  | `b.xor`  |
| nor   | nor.b   |`nor` `!or`  | `b.nor` `!b.or` |
| xnor  | xnor.b  |`xnor` `!xor` | `b.xnor` `!b.xor` |

# Binary
> Designed to be used on `flag` and `b8`-`b128` types

| binary | syntax | info |
|-|-|-|
| left shift 0   | `b.shl.0` | fill right with 0       |
| left shift 1   | `b.shl.1` | fill right with 1       |
| right shift 0  | `b.shr.0` | fill left with 0        |
| right shift 1  | `b.shr.1` | fill left with 1        |
| left shift a   | `b.shl.a` | fill right with MSB (arithmetic) |
| right shift a  | `b.shr.a` | fill left with MSB (arithmetic) |
| left rotate    | `b.rol` | rotate bits to the left |
| right rotate   | `b.ror` | rotate bits to the right |

> For more information about `flag`, check [flag](Language-flag)

# Subscript
> standard table and container item/slice access

| subscript | syntax | info
|-|-|-|
| index | `a[i]` | access to a item from a index |
| bounded index | `a?[i]` | access to a item from a index verified at container bound |
| range | `a[i..j]` | access to a slice from a range |
| bounded range | `a?[i..j]` | access to a slice from a range verified at container bound |


# operation affectation

handled for:
- Arithmetic
- Logical
- Binary

**EBNF**
```ebnf
affectation = operation, "=" ;
```

# Statement overload
Statements can be overloaded by types and special operators.

| statement | operation | info |
|-|-|-|
| `if` `elif` `else` `while` | `if predicat` | expression used directly as condition |
| `for` | `for next` | expression iterable across the loop |
| `for` | `for init` | optional start of the iteration for the expression |

> For more information about `statement overload`, see [extension](Language-Extension)
