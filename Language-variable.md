Variables are statically typed or type inferred.

**EBNF**
```ebnf
variable = kind, name, (variable_typed | variable_inferred) ;
variable_typed = (":", type), ["=", expression] ;
variable_inferred = "=", expression ;
kind = "var" | "val" | "const" | "ref" | "mut" ;
```

# variable kind

There three variable kind:
- `var` mutable variable
- `val` immutable variable (named value)
- `const` compile time evaluated variable
- `ref` read-only capability (on existing variable)
- `mut` read/write capability (on existing variable)

> For more information about `capability`, check [memory and capability](Language-memory-and-capability)

# Assignation
variables are managed by a explicit move mode and capacity assignation
the default affectation `=` is a move semantic except for primitives who are a copy (performance reason)

> For more information about `capability`, check [memory and capability](Language-memory-and-capability)

| assignation mode | syntax | note |
|-|-|-|
| Copy | `lhs copy= rhs`    | For complex types, check for a copy method. For primitives: copy |
| Clone | `lhs clone= rhs`     | For complex types, check for a clone method. For primitives: copy |
| Move | `lhs move= rhs` or `lhs = rhs`   | Revokes all previous capabilities (ref + mut) see explicit Capabilities |

# Operation Assignation
variables can be mofied directly by a arithmetic operation (read/write) operation
`+=` `-=` `*=` `/=` `%mod%=` `%quo%=` `%rem%=` `**=` 

