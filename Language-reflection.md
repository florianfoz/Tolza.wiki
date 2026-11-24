Reflection is a ast modifier and access.

To get a code item ast info, use the introspection syntax `:>`, the type returned will be a builtin special info according to the compiler ast nodes

A reflected info is spliced with the syntax `<:`.

**EBNF**
```ebnf
introspection = ":>", (expression | type) ;
splicing = "<:", info ;
bijection = "<::>", (expression | type) ;
```

A bijection is a splice combined with a introspection : `<::>expr` <=> `<:(:>(expr))`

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
