Reflection is a ast modifier and access.

To get a code item ast info, use the access operator `\`, the type returned will be a builtin special metainfo according to the compiler ast nodes

A info is automatically spliced, but you can use as regular item inside variables. The compiler will investigate the metainfo and inject the target data on usage.

flags reflexion:
```rust
flags FPermissions { Read, Write, Execute }
let first_flag = FPermissions\Flags[0]

fn main() {
  let current_permission = first_flag b.and FPermissions::Execute
  let val_metainfo = current_permission\value

  print("all permissions: ")

  for fname : FPermissions\members {
    print(fname)
  }

  println()

  print("current permission: ${val_metainfo.dump()}")
} 
```
