macro are AST transformers (metacode), so interpreted at compilation time

**EBNF**
```ebnf
macro = "macro", name, "(", params, ")", "->", target, "{", codeblock, "}";
target = "fn" | "type" | "lam" | "var" | "let" | "gen" | "_";
```
Explanation:
- Target permit to precise the object applied, `_` means any
- params must be builtin type `ast`

**e.g.**
```rust
macro pure_async() -> fn { 
  quote {
    #pure
    #async
  }
  fn
}`
```

If the target is not specified the macro is a inplace code constructor

the target can be modified by some fields

examples:
```rust
macro print(expr: ast::Expression) {
  quote { std::console::print(expr) }
}

macro error(expr: ast::Expression) {
  quote { std::console::error(expr) }
}

macro panic(expr: ast::Expression) {
  ...
}

macro log_async(timeout_: f32) -> fn {
  fn.attributes.add(async)
  fn.attributes.add(pure)
  fn.call.before(
    quote {
      var timer = std::time::start()
    }
  )
  fn.code.after(
    quote {
      #print("run time: " + timer as str)
    }
  )
  fn.call.after(
    quote {
      if timer > timeout_ {
        #error("execution takes too long time")
        #panic()
      }
    }
  )
}

#log_async(10)
fn fonc_example() {} ;
```

macros can be exported
```rust
export {
  macro metacode_reused() -> fn {...}
}
```

macro parameters can be simple types resolved at compilation time

or macro parameters can be ast types

