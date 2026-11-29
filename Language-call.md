The language supports two function call conventions: the **C convention**, which uses parentheses, and the **idiomatic convention**, which emphasizes linear execution flow.

| Convention | Syntax | Example |
|-|-|-|
| C | `<callee>(<arguments>)` | `add(a, b)` |
| Idiomatic | `call <callee> <arguments>;` | `call add a b ;` |

# C Convention and Hybrid Calls

The C convention uses parentheses to delimit arguments. It is required for nested calls within an expression.

**EBNF**
```ebnf
c_call = name, "(", args, ")";
args = {arg, [",", arg]} ;
arg = expression | named_arg ;
named_arg = ".", param_name, ":", expression ;
```
**e.g.**
```rust
add(a, b) ;
add(foo(10), b) ;
```
The two conventions can be combined. An idiomatic call may contain a nested C-style call:

**e.g.**
```rust
call add foo(10) b ;
```

Equivalent C expression:

**e.g.**
```rust
add(foo(10), b) ;
```

Unparenthesized nested calls are not allowed. To express sequential operations without nesting, use a pipeline instead.

**e.g.**
```rust
call add foo 10; b ;  // Invalid
call add foo(10) b ;  // Valid: hybrid call
call foo 10 | add last b ; // Valid: pipeline
```

# Named Arguments

Named arguments use the syntax `named_arg = ".", param_name, ":", expression ;` and must appear after all positional arguments.

**e.g.**
```rust
fn connect(host: string, port: u16 = 443, timeout: u32 = 5000) ;

connect("example.com") ;
connect("example.com", 8080, .timeout=1000) ;
connect("example.com", .timeout=1000) ;        
```

Parameters with default values can be supplied positionally or by name. A parameter cannot receive multiple values in the same call.

# Idiomatic Convention and Pipelines

The idiomatic convention begins with `call` and ends with `;`.

## Idiomatic call

**EBNF**
```ebnf
calling = "call", name, args, ";";
args = {arg} ;
arg = expression | named_arg ;
named_arg = ".", param_name, ":", expression ;
```
**e.g.**
```rust
call add a b ;
```
Equivalent C expression:
**e.g.**
```rust
add(a, b)
```

## Pipeline call

The pipe operator (`|`) passes the preceding call's return value to the next call as its first argument by default.

The `call` keyword is unnecessary after the first pipeline stage because `|` already establishes the call context.

**EBNF**
```ebnf
pipe = precedent_expr, "|", name, args ;
```

**e.g.**
```rust
call foo a
   | add b ;
```
Equivalent C expression:
**e.g.**
```rust
add(foo(a), b)
```

> Hint: The pipeline syntax shows the order of calls left to right, unlike C calls


## The `last` Keyword

Use `last` to specify a different argument position for the preceding call's result.

**e.g.**
```rust
call foo b
   | rem a last ;
```
Equivalent C expression:
**e.g.**
```rust
rem(a, foo(b)) ;
```

Rules:

- Without `last`, the preceding result is inserted as the first argument.
- With `last`, the result is inserted at the position marked by `last`.
- Only one `last` is permitted per pipeline stage.
- `last` refers to the result of the immediately preceding stage.

## Complete Example

```rust
call math::subtract 20 5
   | math::multiply 2 last
   | math::add 10
   | console::print ;
```

Equivalent C expression:

```rust
console::print(
    math::add(
        math::multiply(2, math::subtract(20, 5)),
        10
    )
) ;
```

Execution proceeds from left to right: `subtract` returns `15`, `multiply` returns `30`, `add` returns `40`, and `print` receives `40`.

# Universal Namespace

The language uses a universal namespace: all named symbols share one namespace within a given scope, regardless of category. Variables, functions, constants, and types therefore cannot have the same name in the same scope.

```rust
fn foo(x: s32) -> s32 {
    return x + 1;
}

var foo: s32 = 10; // Error: duplicate name
```

This rule simplifies name resolution. Argument boundaries remain governed by the call syntax, independently of name resolution.

# Design Principles

- Linear execution: pipelines follow the order in which operations execute.
- Explicit nesting: parentheses delimit nested-call arguments.
- Predictable binding: positional arguments follow parameter order ; named arguments identify parameters explicitly.
- Universal naming: symbol names cannot collide across categories within the same scope.
