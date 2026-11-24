Reflection is a ast modifier and access.

To get a code item ast info, use the introspect syntax `:>`, the type returned will be a builtin special metainfo according to the compiler ast nodes

A reflected info is spliced with the inject syntax `<:`.

**EBNF**
```ebnf
introspection = ":>", (expression | type) ;
injection = "<:", info
bijection = "<::>", (expression | type) ;
```

A bijection is a injection combined with a introspection : `<::>expr` <=> `<:(:>(expr))`

flags reflexion:
```rust
flags FPermissions { Read, Write, Execute }
let first_flag = :>FPermissions.flags[0]

fn main() {
  let current_permission = <:first_flag b.and FPermissions::Execute
  let val_metainfo = :>current_permission.value

  print("all permissions: ")

  for fname : :>FPermissions.flags {
    print(<:fname)
  }

  println()

  print("current permission: ${val_metainfo.dump()}")
} 
```
