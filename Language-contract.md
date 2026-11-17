Contracts are pre and post conditions defined inside functions signature

Contracts are immutables, there are only checker
The default contract condition mode is `static` 

**EBNF**
```ebnf
contract = contract_elem, {",", contract_elem}, [","];
contract_elem = ("pre" | "post"), condition, "->", cond_effect;
cond_effect = "const", [literal_message] | "assert", [literal_message] | "error", error_literal | "panic", [literal_message]
```

**Preconditions:**
| mode | syntax | info |
|-|-|-|
| static | `pre cond -> const "msg"` | static proof mandatory, no runtime check |
| debug | `pre cond -> assert "msg"` | makes an assertion before the call, only in debug build |
| return runtime | `pre cond -> return MyError` | transform the function return to Result<T, MyError | ...>, check before the call, condition violation will not execute the function then return the error |
| panic runtime | `pre cond -> panic "msg"` | engage a panic behavior before the call, panic can be catched or will terminate the process |

> on `debug` and runtime mode, the compiler will try to avoid runtime checking if the values are statically evaluable

**Postcondition:**
| mode | syntax | info |
|-|-|-|
| static | `post cond -> const "msg"` | static contract verification |
| debug | `post cond -> assert "msg"` | makes an assertion after the call, only in debug build |
| runtime | `post cond -> MyError` | transform the function return to Result<T, ... | E>, check after the call, condition violation return the error |
| runtime | `post cond -> panic "msg"` | engage a panic behavior after the call, panic can be catched or will terminate the process |

On postconditions, the returned value is reachable with the special keyword `last`

e.g.
```rust
fn foo(x: ssize) -> ssize // real return Result<ssize, error::bad_sign | error::bad_value>
  pre x > 0 -> math::bad_sign
  post last >= x -> math::bad_value
{ ... }

fn main() {
  let result = foo(10)
  match result {
  Ok(val) => println(val)
  Err(msg) => println(msg)
  }
}
```
