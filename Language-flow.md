# If Elif Else
control flow by condition

| flow | syntax codeblock | syntax inline |
|-|-|-|
| if | `if <condition> { ... }` | `if <condition> => ...` |
| elif | `elif <condition> { ... }` | `elif <condition> => ...` |
| else | `else { ... }` | `else ...` |

## binding condition
you can declare a local [binding](language-binding) inside the condition:
```
if/elif <mode> bind_name as <T> { ... }
```
A additive condition is possible after the binding condition:
```
if/elif <mode> bind_name as <T>; <condition> {}
```

> Note: the capability binded must be respect the origin variable capability : check [Capabiliy](Language-Capability)

## Ternary if
Ternary if is a control flow for value fields
```
if <condition> => <true statement>
if <condition> { }
if <condition> => <true_statement> else <false_statement>
if <condition> {} else {}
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
| codeblock | `<evaluator> => { ... }` |
| inline | `<evaluator> => ...` |

e.g.
| type | syntax |
|-|-|
| compare literal integral | `10 =>` |
| compare literal string | `"hello" =>` |
| compare value | `_ > 100 =>` |
| compare in range | `10..=30 =>` |
| match [binding](language-binding) | `<mode> bind_name as <T> =>` |
| match [binding](language-binding) and compare | `<mode> bind_name as <T>; bind_name > 10 =>` |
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
| for [binding](language-binding) item | `for [index] <mode> bind_item in <slice/collection> { ... }` |  |

>Inline case: `for ... => <expression>`

# Goto Statement
The goto statement is scoped, you can use it without fear.

| state | syntax |
|-|-|
| go to and label | `goto name` |
| label definition | `label name {...}` `label name => ...` |

