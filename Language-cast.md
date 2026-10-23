The casting is designed to represent values in another type

The casting can engage a memory reinterpretation, bultin conversion or a call conversion 

**EBNF**
```ebnf
casting = value, ("as" | "as?" | "as!"), type ;
```

# static cast
Use the keyword `as`.

The casting is compiletime checked.

# conditionnal cast
Use the keyword `as?`.

Must be used inside a conditional control flow.

# reinterpret cast
Use the keyword `as!`.

The casting will reinterpret the memory view through the specified type

> Note: is the equivalent of LLVM getelementptr  
