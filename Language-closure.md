use `lam` keyword to declare a lambda, considered as anonymous function

**EBNF**
```ebnf
lambda = "lam", [name], [closure], ["(" params ")"], ["->" return_type], (("=>" instruction) | codeblock) ;
```

> same calling as function


# closure
closure determine which variables captured to pass inside the codeblock

**EBNF**
```ebnf
closure = "[", [mode], closure_list, "]";
closure_list = closure_elem, {",", closure_elem}, [","];
closure_elem = mode, name ;
mode = "val" | "ref" | "mut" | "move";
```


## capture
to capture variables in declaration scopes

if a alone mode is declared (`[mode]`, `[mode, ...]`), the context will be captured with this mode, 
it remain possible to specify explicit pass mode to variables `[..., mode name, ...]`

e.g.
| target | capture all | explicit capture |
|-|-|-|
| capture as mutable | `[mut]` | `[val, mut a, mut b]` |
| capture as reference | `[ref]` | `[ref, mut a, val b]` |
| to copy all variables | `[val]` | `[val, ref a, mut b]` |



