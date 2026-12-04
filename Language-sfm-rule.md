# Deprecated

A rule is a static match case based only on the evaluation of form facets.

A rule guarantees that any form allowed to execute it will follow at least one valid case path derived from its composition, case path evaluation resolved at compile time.

**EBNF**
```ebnf
rule = "rule", name, [generic], "(", params, ")", [contract], "{", 
  rule_cases,
  default_case,
"}";
rule_cases = rule_case, {",", rule_case}, ",";
rule_case = bindings, ("=>", instruction | "{", instructions, "}") ;
bindings = binding, {";", binding} ;
binding = mode, name, "as", facet_type ;
mode = "ref" | "mut";
default_case = "_", ("=>", instruction | "{", instructions, "}") ;
```

Rules are callable only by an form instance by the arrow `->` accessor.
**e.g.**
```rust
var my_player = Player::{CId.name = "Marc"}
my_player->Jump(100)
```

> Note: if none match occurs, a compilation error occurs

To declare a composition, use a binding with some restrictions:
- only two mods permitted: `ref`, `mut`
- mandatory type specifier only on facets
- additional condition prohibied
- target specifier prohibied (the rule specify already the target such as `match` flow)

> For more information about `binding`, check [binding](Language-binding) 

**rule case e.g.**
```rust
mut c1 as CCompType1; mut c2 as CCompType2; ... {...}
```
Explanation: the compiler will check if the form have the specified composition.

The facets fileds are accessible by the binding name `c1` and `c2`

> Note: A `view` can be used in a composition evaluator, his facets fields stay accessible by the binding (so facets fields in view are accessibles)  

Like `match` statement, a default behaviour can be specified `_ => ...`
> Note: But the rule will be executable by any form

full form definition **e.g.**
```rust
rule name<generic_parameters>(parameters) {
  mut ct1 as CType1; mut ct2 as CType2 { // case A
    call(ct1, param..., ct2)
    call(ct2)
  }
  mut rt as Role_Type { // case B
    call(rt)
    call(rt.CType1, rt.CType3)
    return
  }
  _ { call() }// case C
}
```
Flow explanation :   
- Form have A + B + C composition -> run A + B and stop (return)
- Form have A + C composition -> run A + C and stop (no more statement)
- Form have A composition -> run A and stop (no other compatible statement)
- Form have C composition -> run C and stop (no more statement)
- Form have B + C composition -> run B and stop (return)

> Note: It's possible to define any instructions, but it's not recommended to keep the Single Responsibility Principle. Rules must be considered like a function dispatcher on forms composition


# Rules Simplification Example
```rust
rule move(val new_pos: xyz_pos, val vel: f32) {
  mut pos as CPosition ; mut phy as CPhysic {
    move_form(pos, phy, new_pos, vel) 
  }
}
```
calling
```rust
player->move((10.0, 20.0, 30.0), 5.0)
```

