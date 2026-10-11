# If Elif Else
control flow by condition

| flow | syntax codeblock | syntax inline |
|-|-|-|
| if | `if <condition> { ... }` | `if <condition> => ...` |
| elif | `elif <condition> { ... }` | `elif <condition> => ...` |
| else | `else { ... }` | `else ...` |

## binding condition
you can declare a local [binding](/language-binding) inside the condition:
| capability | syntax | effect |
|-|-|-|
| reference | `if ref my_bind = my_val as Type { ... }` | will bind a immutable reference on my_val if the Type cast is possible |
| mutable | `if mut my_bind = my_val as Type { ... }` | will bind a mutable reference on my_val if the Type cast is possible |
| value | `if val my_bind = my_val as Type { ... }` | will create a copy on my_val if the Type cast is possible |

> Note: the capability binded must be respect the origin variable capability : check (Capabiliy)[/Language-Capability]

## Ternary if
Ternary if is a control flow for value fields
```
if <condition> => <true statement>
if <condition> => <true_statement> else <false_statement>
```

# Match
Match statement control flow for code logic by matching comparison on value. 

Execution stop to the case executed. Or use metacode `# fallthrough`
```
match <value> {
  // case states ...
}
```

## Case Statement
Define inside match

| statement case | syntax |
|-|-|
| case codeblock | `<evaluator> => { ... }` |
| case inline | `<evaluator> => ...` |

e.g.
| type | syntax |
|-|-|
| compare literal integral | `10 =>` |
| compare literal string | `"hello" =>` |
| compare value | `if val > 100 =>` |
| compare in range | `10..=30 =>` |
| match [binding](/language-binding) | `a as Some =>` |
| match [binding](/language-binding) and compare | `a as Some if a > 10 =>` |
| match on enum | `EEnum::Elem =>` |
| other case | `_ =>` | 

# Loop
Highlty not recommended

| statement type | syntax |
|-|-|
| codeblock | `loop { ... }` |
| inline | `loop => ...` |

# While
| statement type | syntax |
|-|-|
| codeblock | `while <condition> { ... }` |
| inline | `while <condition> => ...` |

# Do-while Statement
| statement type | syntax |
|-|-|
| codeblock | `do { ... } while <condition>;` |
| inline | `do => ... while <condition>;` |

# For Loop Statement
For loop can be used on range, slice, collection and map

Syntax:

| statement type | syntax | info |
|-|-|-|
| for index | `for <index> in <range> [step <constant>] { ... }` | can use `step` after `<range>` |
| for [binding](/language-binding) item | `for [<index>] mut/ref/val/move <item> in <slice/collection> { ... }` |  |

>Inline case: `for ... => <expression>`

# Goto Statement
The goto statement is scoped, you can use it without fear.

| state | syntax |
|-|-|
| go to and label | `goto name` |
| label definition | `label name {...}` `label name => ...` |

