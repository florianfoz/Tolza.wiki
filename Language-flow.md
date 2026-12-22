# If Elif Else
control flow by condition

```ebnf
flow = ("if", condition | "elif", condition | "else"), ("=>", instruction | codeblock) ;
```

## binding condition
you can declare a local binding inside the condition:
```ebnf
cond_bind = ("if" | "elif"), bind, ["and", additive_condition], ("=>", instruction | codeblock) ;
```
**e.g.**
```rust
if ref my_val: Some = result => print("val: ${my_val}")
```
A additive condition is possible after the binding condition:
```ebnf
if ref my_val: Some = result and my_val > 0 => print("val: ${my_val}")
```

> For more information about `binding`, check [Binding](Language-binding)

Note: the capability binded must be respect the origin variable capability.

> For more information about `capability`, check [Capabiliy](Language-Capability)

## Ternary if
Ternary if is a if control flow returnable inside a expression context:

**affectation e.g.**
```rust
var my_var = if my_expr { my_code... return my_val } elif { my_code... return my_val } else { return my_default } 
```
**argument e.g.**
```
foo(if rand() { operations... return val } else { return 0 } )
```

> Note: all `if` `elif` `else` cases must return and return the same type


# Match
Match statement control flow for code logic by matching comparison on value. 

Execution stop to the case executed. Or use metacode `@ fallthrough`.

```ebnf
match = "match", expression_value, "{",
  match_list,
  [default_case],
"}";
match_list = match_case, {",", match_case}, ",";
match_case = (literal | comparison | bind), "=>", (instruction | codeblock) ;
default_case = "_", "=>", (instruction | codeblock), [","];
```

## Match Cases
There is some cases to match the targered variable.

e.g.
| type | syntax |
|-|-|
| compare literal integral | `10 =>` |
| compare literal string | `"hello" =>` |
| compare value | `_ > 100 =>` |
| compare in range | `10..=30 =>` |
| match binding  | `ref bind_name: MyEnum::MyElem =>` |
| match binding and compare | `ref bind_name: MyEnum::MyElem and bind_name > 10 =>` |
| match on untyped enum elem or flag | `EEnum::Elem =>` |
| other case | `_ =>` | 

Note: the `_` keyword is the placeholder of the targered variable, useful for comparison.

Warning: the `_` keyword alone before `=>` is simply the default case, not a placeholder logic. 

> For more information about `binding`, check [Binding](Language-binding)


# Loop
Highlty not recommended.

**EBNF**
```ebnf
loop = "loop", ("=>", instruction | codeblock) ;
```

> The loop must be ended by a no-return call, or a `break`, or a `return` instruction 

# While
Better than loop.

**EBNF**
```ebnf
while = "while", condition, ("=>", instruction | codeblock) ;
```

> The while covers `break` and `continue` instructions. 


# Do-while Statement
A while executed before checking the condition.

**EBNF**
```ebnf
do_while = "do", ("=>", instruction | codeblock), "while", condition, ";";
```

> Warning, the instruction ending `;` is mandatory after the condition, to avoid any ambiguity.


# For Loop Statement
For loop can be used on range, and iterable types...

**EBNF**
```ebnf
for = "for", ([idx_name, ","], bind | [idx_name, "in"], target) ; 
```
e.g. indexed
```rust
for i in 0..10 {...}
```
e.g. controlled loop
```rust
for 0..10 {...}
```
e.g. binding
```rust
for ref item in inventory {...}
```


> For more information about `binding`, check [Binding](Language-binding)


## For Loop on iterable types
to iterate through a for loop, the type must have a cast extension to `std::Iterator<T>`

**user code:**
```rust
for mut item in my_iterable {...}
```
**conceptual code generated:**
```rust
{
  var iter = my_iterable as std::Iterator<T>;

  loop {
    match iter {
      None => break
      mut item as Some => {...}
    }
  }
}
```

> For more information about `extension`, check [Extension](Language-Extension)

# Once Statement
A once is executed only one time depending of his scope:
- `function scope`: only one time on the first function call.
- `loop scope`: one one time on the first iteration.

**EBNF**
```ebnf
once = "once", ("=>", instruction | codeblock) ; 
```

> Note: do NOT consider this flow statement as a compile time statement such as a static variable.

# Goto Statement
The goto statement is scoped, jumps can't be realised outside a function scope, goto labels are unreacheable outside a goto jump, you can use it without fear `:)`.

A goto label executed will resume the execution flow after the label definition.

**EBNF**
```ebnf
goto = "goto", name ;
goto_label = "label", name, ("=>", instruction | codeblock) ;
```
**e.g.**
```rust
fn safe_div(val a: ssize, val b: ssize) -> ssize? {
  if (b == 0) goto div_zero

  print("valid division terms")

  label div_zero => return None

  return a / b
}
```
scenario 1: if b == 1, the goto jump is not realised, the goto label is never executed, the print will be called and the function will return a / b
scenario 1: if b == 0, the goto jump is realised, the goto label is executed, the function will return None

> Note: if the label div_zero dosen't have a return, the division return a / b will be executed after the goto jump

