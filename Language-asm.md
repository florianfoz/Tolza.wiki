To make inline assembly code directly added in the final generation use asm codeblock:
```
asm [<closure>] {...}
```

> For the closure syntax, check [lambda and closure](Language-Closure)

LLVM can check some code error inside assembly instructions, but use asm codeblock wisely.

e.g.
```
fn add(val a: i32, val b: i32) -> i32 {
  val result = 0
  
  asm [ref a, ref b, mut result] {
    mov eax, @a
    mov ebx, @b
    add eax, ebx
    mov @result, eax
  }
  return result
}
```

>Note: Considered unsafe by nature.
