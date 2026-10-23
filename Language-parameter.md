parameters are managed by a pass mode and a type base

**EBNF**
```ebnf
parameter = mode, name, ":", type, ["=", default_expr] ;
mode = "val" | "ref" | "mut" | "move" | "addr" | "const" ;
```

> default parameters always ordered at the end

# Pass Modes
There is 6 pass modes:
| mode | info |
|-|-|
| `ref` | by reference (immutable), default value permitted
| `mut` | by mutation (mutable)
| `val` | by copy forced, default value permitted
| `move` | by move semantic
| `addr` | only pointer address manipulation
| `const` | compile time evaluated
| `...` | Variadic, non typed (C convention)

>Note: variadic is technically not a pass mode, it's permit multiple parameters with a explicit pass mode and type 

## Type effect on pass mode
| mode | primitive | complex type |
|-|-|-|
| `ref` | copy | sub `ref` capability
| `mut` | sub `mut` capability | IDEM
| `val` | copy | copy
| `move` | copy, and invalidate origin | IDEM 
| `addr` | only `b8`-`b128` | only `ptr'T`
| `const` | compile time evaluated

## variable and capability effect on pass mode
| mode | `var` variable | `val` variable | `const` variable | ref capability | mut capability
|-|-|-|-|-|-|
| `ref` | `ref` capability | `ref` capability  | `ref` capability | sub `ref` capability | ILLEGAL 
| `mut` | `mut` capability | ILLEGAL | ILLEGAL | ILLEGAL | sub `mut` capability 
| `val` | copy | copy | copy | copy | copy
| `move` | moved | copy | copy | moved | moved 
| `addr` | only raw pointer `ptr'T` | ILLEGAL | ILLEGAL | ILLEGAL | ILLEGAL
| `const` | ILLEGAL | ILLEGAL | compile time evaluated | ILLEGAL | ILLEGAL

> For more information about `capability`, check [capability](Language-memory-and-capability)

## by Pointer
| mode | ptr | info |
|-|-|-|
| `ref` | ref ptr, ref pointee | only if the compiler can check the pointer origin for capability
| `mut` | ref ptr, mut pointee | only if the compiler can check the pointer origin for capability
| `val` | copy ptr address |
| `move` | moved | 
| `addr` | mutable ptr | mutable pointee 

# Parameter Arrangement Rules

call argument ordering left to right: positional -> named -> variadic args
> Note: optional arguments are from parameter with optional type modifier `?` or with a default value


