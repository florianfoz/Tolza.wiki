parameters are managed by a pass mode and a type base

# Pass Modes
There is 6 pass modes:
| mode | syntax | info |
|-|-|-|
| `ref` | `ref name: T [= default_val]` | by reference (immutable)
| `mut` | `mut name: T` | by mutation (mutable)
| `val` | `val name: T [= default_val]` | by copy forced
| `move` | `move name: T` | by move semantic
| `addr` | `addr name: T` | only pointer address manipulation
| `...` | `<pass_mode> args: T...` | Variadic, non type (C convention) : `ptr'u0`

>Note: variadic is technically not a pass mode, it's permit multiple parameters with a pass mode and type 
>any pass mode can be optional with the type modifier `?`, not necessary for parameters with a default value

## by Type
| mode | primitive | complex type |
|-|-|-|
| `ref` | `copy` | add `ref`
| `mut` | local `mut` capbility, no calling scope `mut`/`ref` revoked | idem
| `val` | `copy` | call `copy`
| `move` | `copy` | `move` and invalidate origin 
| `addr` | only `b8`-`b128` | only `ptr'T`

## by Capability
| mode | regular variable | ref | mut
|-|-|-|-|
| `ref` | ref borrow | sub ref borrow | NO 
| `mut` | mut borrow | sub ref borrow | sub mut borrow 
| `val` | read operation, call copy | idem | idem 
| `move` | moved | ref moved | mut moved 
| `addr` | only raw pointer `ptr'T` | NO | NO

## by Pointer
| mode | ptr | 
|-|-|-|-|
| `ref` | ref ptr, ref pointee | only if the compiler can check the pointer origin for borrowing
| `mut` | ref ptr, mut pointee | only if the compiler can check the pointer origin for borrowing
| `val` | copy ptr address |
| `move` | moved | 
| `addr` | mutable ptr, mutable pointee 

# Parameter Arrangement Rules

call parameter ordering left to right: positional -> named -> variadic args
> Note: optional arguments are from parameter with optional type modifier `?` of with a default value

| case | case info | call | call info |
|-|-|-|-|
| `fn(mut a: i32, mut b: i32)` | Mandatory arguments (no default value) must be specified by their position or name | `(value_a, b= value_b)` | value_a on a, value_b on b |
| `fn(val a: i32 = 0, mut b: i32)` | If a optional argument is before a mandatory argument, you mut discriminate arguments proprely | `(None, valueb)` or `(b= valueb)` | Optional arguments can be used without None | 
| `fn(mut a: i32, mut args: i32...)` | The variadic argument case is always optional despite of his pass mode | `(value_a ...value_arg1, value_arg2)` or `(value_a)` | Variadic args list must begins with `...` token |

