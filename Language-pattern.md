A pattern introduces a local variable(s) binded and/or some comparison logic from a value provided by a specific context, such as a conditional expression, a collection iteration, or a pattern match.

Patterns follow the same ownership, mutability, copying, and move semantics as regular local variable declarations. Their syntax varies depending on the context in which the variable is introduced.

A pattern dose not generate a distinct kind of variable. It is a way to declare a local variable within a flow construct, where the construct determines how the value is obtained and when the variable becomes available.
The pattern is a conditional expression (returns a boolean type), so a pattern can be combined whith a "and" binary operator directly inside statement conditions. 

Variables binded are projected to the right to the `and` condition and the success scope.

**EBNF**
```ebnf
binding = mode, (name | "[", fields, "]"), [":", corresponding_type], ["=", target] ;
fields = field, {",", field} ;
filed = [field_target], (bind | ignore | literal) ;
bind = [mode], name ;
ignore = "_" ;
mode = "mut" | "ref" | "val" | "move" ;
```

> the first mandatory `mode` is the default mode applied if a bind element don't have explicit mode

- `corresponding_type` is for enum pattern matching, and for struct use composition
- `field_target` is the access by path or member access on any type field
- `bind` creates a local variable scoped inside the successful case and binded to the corresponding field
- `literal` creates a equal comparison between the corresponding field and the literal
- `ignore` avoid any comparison and variable binding

> Hint: for more elaborated condition on field, bind a local variable on the field then define the condition after the pattern + `and` condition

# Binding modes
A binding can use one of the following modes:

- `ref`: Immutable reference binding.
- `mut`: Mutable reference binding.
- `val`: Copy binding. Although technically not a reference binding, it provides ergonomic value access.
- `move`: Move binding.

These modes are also used in regular variable declarations and parameter passing. Their semantics remain consistent across contexts.


# Conditionnal pattern
A conditional pattern introduces a local variable from a source value subject to a type constraint:
The variable is available within the successful scope of the construct, such as an if, elif, or while body.

All of this inside the flow condition:

**EBNF**
```ebnf
flow = ("if" | "elif" | "while"), binding, (("=>", instruction) | codeblock) ;
```
**e.g.**
```rust
if mut value: MyEnum::Some = my_enum and value > 10 {...}
```

## Collection pattern

A **restricted form** of pattern can be used to iterate over collections and bind to collection item.

classic collection:

**EBNF**
```ebnf
for = "for", [index_name ","], binding, "in", collection (("=>", instruction) | codeblock) ;
binding = mode, (name | "[", fields, "]") ;
fields = field, {",", field} ;
filed = [field_target], (bind | ignore) ;
```
**e.g.**
```rust
for i, ref elem in my_list { 
  print("elem number ${i}: ${elem})
}
```
map 
**e.g.**
```rust
for mut [ref key, value] in my_map {
  if key == "first" => value = 0
}
```

> index_name is a conventional notation (specify any identifier) after "for" key to get the iteration counter, it's not a binding but a low-level access 


# Match pattern
Match pattern permit to select enum state then bind values and define some conditions:

> the target expression for the pattern is already defined by `match` control flow

**EBNF**
```ebnf
match_case = match_pattern, "=>", (instruction | codeblock) ;
```
**e.g.**
```rust
match my_enum {
  mut value: MyEnum::Some and value > 10 => {...}
  mut [5, _, c]: MyEnum::SomeTuple and c > 10 => {...}
  ref err: MyEnum::Error => {...}
  MyEnum::None => {...}
}
```

The binding uses the value targeted by the match expression. The pattern determines the conditions under which the branch applies, while the binding mode determines how the value is accessed with optional additive condition.

# Unpack pattern
A **restricted form** of pattern can introduce multiple local variables by unpacking a tuple:

**EBNF**
```ebnf
unpacking = mode, "[", binds, "]", "=", target_expr ;
binds = bind, {",", bind} ;
bind = [mode], name | "_";
```
**e.g.**
```rust
var my_tuple: (ssize, fsize, str) = (10, 5.0f, "my_tuple")
mut [a, b, _] = my_tuple
```

Each variable can specify its own binding mode.

## Design principles

Patterns reuse the language's existing variable declaration modes rather than introducing a separate ownership or mutability model.

The surrounding construct determines the source value and the scope in which the variable is available. The binding mode determines how the value is accessed, while applicable type constraints and patterns determine how the value is interpreted.

A pattern is therefore a way to introduce a local variable from a flow or pattern context, not a distinct kind of variable.