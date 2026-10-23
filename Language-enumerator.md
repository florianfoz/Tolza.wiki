Enumerators are discrimated unions.

Use `enum` keyword to declare a enumerator

**EBNF**
```ebnf
enum = "enum", name, "{",
  elem_list,
"}", [";"];
elem_list = elem, {",", elem}, [","];
elem = [mode], name, [":", type];
mode = "val" | "ref" | "mut";
```
**e.g.**
```rust
enum EInteractIssue {
  val ItemPickUp: (Item, isize),
  val Damage: isize,
  val EarnCoins: isize,
  None,
}
```

A untyped enum element must not have mode keyword. 

>Note: for a true untyped enum, prefer the `flag` bultin type

>For more information about `flag`, check (flag)[Language-flag]

# Instance usage

To create a new instance of enum, use the new instruction:
```rust
var my_enum = new EInteractIssue::Damage(10)
```
To access at enum instance, the type resolution is mandatory

# check by bind cast  
```rust
if mut damage as EInteractIssue::Damage in my_enum {
  damage += 1
}
elif mut coins as EInteractIssue::EarnCoins in my_enum ? coins > 0 {
  coins -= 1
}
...
```

# check by match
match control flow is designed to be operational on enumerators
```rust
match my_enum {
  mut damage as EInteraction::Damage => damage += 1,
  mut coins as EInteraction::EarnCoins ? coins > 0 => coins -= 1,
  _ => {},
}
```

# Anonymous enum
it's possible to declare anonymous enum

**EBNF**
```ebnf
anonymous_enum = type, "|", type, {"|", type} ;
```

The compiler will check if types are respected.

e.g. 
```rust
fn search(ref elems: [Elem; ..], ref name: str) -> Elem(elems) | str | None {...}

match search(items, "sword") {
  ref found as Elem => ...,
  ref err_str as str => ...,
  None => ...,
}
```
