To make inline assembly code directly added in the final generation use asm codeblock:

**EBNF**
```ebnf
asm = "asm", "[" closure "]" {...}
```

> For more information about `closures`, check [lambda and closure](Language-closure)

Captured variables permit to use them inside the assembly code with the prefix `@`

LLVM can check some code error inside assembly instructions, but use asm codeblock wisely.

The machine code inside the codeblock will be transferred directly to llvm.

**e.g.**
```rust
fn add(val a: s32, val b: s32) -> s32 {
  var result = 0
  
  asm [ref a, ref b, mut result] {
    mov eax, [a]
    mov ebx, [b]
    add eax, ebx
    mov [result], eax
  }
  return result
}
```

>Note: Considered unsafe by nature.
