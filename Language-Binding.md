# Bindings

A binding introduces a local variable from a value provided by a specific context, such as a conditional expression, a collection iteration, or a pattern match.

Bindings follow the same ownership, mutability, copying, and move semantics as regular local variable declarations. Their syntax varies depending on the context in which the variable is introduced.

A binding is not a distinct kind of variable. It is a way to declare a local variable within a flow construct, where the construct determines how the value is obtained and when the variable becomes available.

## Binding modes

A binding can use one of the following modes:

- `ref`: Immutable reference binding.
- `mut`: Mutable reference binding.
- `val`: Copy binding. Although technically not a reference binding, it provides ergonomic value access.
- `move`: Move binding.

These modes are also used in regular variable declarations and parameter passing. Their semantics remain consistent across contexts.

## Unpack binding

A binding can introduce multiple local variables by unpacking a supported aggregate:
```
<mod1> <name1>, <mod2> <name2>, ...
```
Each variable can specify its own binding mode.

Unpack bindings are useful for extracting values from facets, forms, tuples, and other supported aggregate types.

## Conditional binding

A conditional binding introduces a local variable from a source value subject to a type constraint:
```
<mod> <binding_name> = <source> as <T>
```
The variable is available within the successful scope of the construct, such as an if, elif, or while body.

Example:
```
if ref user = value as User {
  // user is available in this scope
}
```
The as operator retains its regular semantics: it is a cast whose validity is checked at compile time. The binding syntax determines how the local variable is introduced and scoped.

## Collection binding

Bindings can be used to iterate over collections.

| Collection | Syntax | Description |
|-|-|-|
| Array, list, or other homogeneous sequence | `for [index], <mod> <item_name> in <collection> { ... }` | Introduces a variable for each item, optionally exposing its index. |
| Map | `for [index], <mod> <key_name>, <mod> <value_name> in <map> { ... }` | Unpacks each entry into its key and value, optionally exposing its index. |

Each variable can specify its own binding mode.

Examples:
```
for ref item in items {
  // item refers to the current item
}

for ref key, val value in map {
  // key and value are available in the loop body
}
```
## Match binding

A binding can introduce a local variable within a match pattern:
```
match value {
  <mod> <binding_name> as <T> => {
    ...
  }
}
```
The match expression already provides the value to be matched, so no explicit source assignment is required.

Example:
```
match value {
  ref user as User => {
    // user is available in this branch
  }
}
```
The binding uses the value targeted by the match expression. The pattern determines the conditions under which the branch applies, while the binding mode determines how the value is accessed.

## Design principles

Bindings reuse the language's existing variable declaration modes rather than introducing a separate ownership or mutability model.

The surrounding construct determines the source value and the scope in which the variable is available. The binding mode determines how the value is accessed, while applicable type constraints and patterns determine how the value is interpreted.

A binding is therefore a way to introduce a local variable from a flow or pattern context, not a distinct kind of variable.