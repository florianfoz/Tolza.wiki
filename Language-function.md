Use `fn` keyword to declare a function

a function can have parameters, return, contract.

**EBNF**
```ebnf
function = "fn", name, "(", params, ")", ["->", return], [contract], (codeblock | ";") ;
```

> For more information about `parameter`, check [parameter](Language-parameter)

> For more information about `contract`, check [contract](Language-contract)

Some function axiom:
- function overloading is prohibed
- no name shadowing permitted for local variables

A local variable can have unique and persistent memory address between calls with `# static` metacode

> For more information about `variable`, check [variable](Language-variable)