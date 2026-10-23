A binding introduces a local variable(s) from a value provided by a specific context, such as a conditional expression, a collection iteration, or a pattern match.

Bindings follow the same ownership, mutability, copying, and move semantics as regular local variable declarations. Their syntax varies depending on the context in which the variable is introduced.

A binding is not a distinct kind of variable. It is a way to declare a local variable within a flow construct, where the construct determines how the value is obtained and when the variable becomes available.

**EBNF**
```ebnf
binding = mode, (name | "[", name_list, "]"), bind_specifier ;
name_list = bind_elem, {",", bind_elem} ;
bind_elem = [mode], name | "_";
mode = "mut" | "ref" | "val" | "move";
bind_specifier =  [bind_cast], [bind_target], [bind_condition];
bind_cast = "as", type ;
bind_target = "in", target ;
bind_condition = "?", condition ;
```

> the first mandatory mode is the default mode applied if a bind element don't have explicit mode

# Binding specifiers
A binding can most of the time indicate some specifiers (cumulative):

- `bind cast` if the target don't have a defined type, or elements need to access to specific type context
- `bind target` a pattern need a variable to apply his pattern
- `bind condition ` add a sub condition after successful binding 

# Binding modes
A binding can use one of the following modes:

- `ref`: Immutable reference binding.
- `mut`: Mutable reference binding.
- `val`: Copy binding. Although technically not a reference binding, it provides ergonomic value access.
- `move`: Move binding.

These modes are also used in regular variable declarations and parameter passing. Their semantics remain consistent across contexts.


# Conditionnal binding
A conditional binding introduces a local variable from a source value subject to a type constraint:
The variable is available within the successful scope of the construct, such as an if, elif, or while body.

All of this inside the flow condition:

**EBNF**
```ebnf
flow = ("if" | "elif" | "while"), binding, (("=>", instruction) | codeblock) ;
```
**e.g.**
```rust
if mut value as MyEnum::Some in my_enum ? value > 10 {...}
```

## Collection binding

Bindings can be used to iterate over collections.

classic collection:
**EBNF**
```
for = "for", [index_name ","], binding, (("=>", instruction) | codeblock) ;
```
**e.g.**
```rust
for i, ref elem in my_list { 
  print("elem number ${i}: ${elem})
}
```
map **e.g.**
```rust
for mut [ref key, value] in my_map {
  if key == "first" => value = 0
}
```

> index_name is a conventional notation (specify any identifier) after "for" key to get the iteration counter, it's not a binding but a low-level access 


# Match binding
Match binding permit to select enum state then bind values:

> no target specification needed inside the binding expression, because the match flow indicate already the target

**EBNF**
```ebnf
match_case = match_binding, "=>", (instruction | codeblock) ;
```
**e.g.**
```rust
match my_enum {
  mut value as MyEnum::Some ? value > 10 => {...}
  mut [a, _, c] as MyEnum::SomeTuple ? value > 10 => {...}
  ref err as MyEnum::Error => {...}
}
```

The binding uses the value targeted by the match expression. The pattern determines the conditions under which the branch applies, while the binding mode determines how the value is accessed with optional additive condition.

# Unpack binding
A binding can introduce multiple local variables by unpacking a tuple:

**EBNF**
```ebnf
unpacking = mode, bind_name, "in", target_expr ;
```
**e.g.**
```rust
var my_tuple: (ssize, fsize, str) = (10, 5.0f, "my_tuple")
mut [a, b, _] in my_tuple
```

Each variable can specify its own binding mode.

# binding pattern

Bindings are also used with patterns.

> For more information about `pattern`, check [pattern](Language-pattern)

## Design principles

Bindings reuse the language's existing variable declaration modes rather than introducing a separate ownership or mutability model.

The surrounding construct determines the source value and the scope in which the variable is available. The binding mode determines how the value is accessed, while applicable type constraints and patterns determine how the value is interpreted.

A binding is therefore a way to introduce a local variable from a flow or pattern context, not a distinct kind of variable.