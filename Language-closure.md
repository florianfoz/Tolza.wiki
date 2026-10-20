> use `lam` keyword to declare a lambda, considered as anonymous function
```
lam [<name>]['['<capture>']'][(<params>)] [-> <return_type>] { ... }
```

| type | syntax | utility |
|-|-|-|
| named lambda | `lam l_name[capture](parameters) -> return {...}` | for local logic reusable |
| anonymous lambda | `lam [capture](parameters) -> return {...}` | for call argument typed as prototype |
| pure lambda | `lam {...}` | for local return |

> same calling as function

# Capture
to capture variables in scopes

| target | capture all | explicit capture |
|-|-|-|
| capture as mutable | `[mut]` | `[val, mut a, mut b]` |
| capture as reference | `[ref]` | `[ref, mut a, val b]` |
| to copy all variables | `[val]` | `[val, ref a, mut b]` |



