# Deprecated

Use `facet` keyword to declare a facet

Is a contigous list of variables, default values are required to avoid any undetermined value.

**EBNF**
```ebnf
facet = "facet", name, [generic], "{", 
  facet_field,
"}";
facet_fields = facet_field, [",", facet_field], [","];
facet_field = mode, name, ":", type, ["=", (default_value | "uninit")];
mode = "val" | "ref" | "mut";
```
**e.g.**
```rust
facet name<gen_args> {
  val field_name: type<gen_args> = default_value,
}
```

> the value `uninit` is a special annotation to specify non zeroed memory at instanciation (for c interoperability)

# Literal facet declaration
**EBNF**
```ebnf
literal = "new", name, "{", [literal_fields], "}";
literal_fields = literal_field, {",", literal_field} ;
literal_field = ".", field_name, "=", (expression | "uninit") ;
```
A facet used in function parameter or extended is a guarantee of the presence of the values (or on entitity as long as the form have the facet expected).

# Facet Field form Facet/Form type
A field is a primtive type or an facet/form reference, no inline facet/form field are accepted. To keep the composition clean.

Facets can't handle a nested form/facet value for contigous memory sanity and avoid infinitive structures loop. When an form is specified, it's always a reference to an form instance.

There is differents usage mod of form who define the pointer type.

Filed form/facet typed mode 
| mode | syntax | behaviour |
|-|-|-|
| pointer | `ref name: FormT // or CompT` | non-nullable, reference, same lifetime |
| pointer | `mut name: FormT // or CompT` | non-nullable, mutable reference, same lifetime |
| pointer | `val name: ptr'FormT // or CompT` | nullable, raw pointer, independent lifetime |
| pointer | `val name: FormT // or CompT` | ILLEGAL |

> Tips: extend del on facets to manage pointer lifetime on form type field

# Facet as parameter type
a facet as parameter garantee their field access

**e.g.**
```rust
type xyz_pos = (x: f32, y: f32, z: f32)

fn move_form(mut pos: CPosition, mut phy: CPhysic, val new_pos: xyz_pos, val vel: f32) {
  pos.x copy= new_pos.x
  pos.y copy= new_pos.y
  pos.z copy= new_pos.z
  phy.vel copy= vel
}
```

note a `view` or a `rule` can simplify the function declaration and call

# View
Use `view` keyword to declare a view
 
Views are a package of facets to check if forms have some facets
useful for simple generic functions or rule case !

**EBNF**
```ebnf
view = "view", name, "{", facets, "}";
facets = facet_name, {",", facet_name}, [","];
```

> A view cannot be used in an form composition, it's a generic/rule_case/parameter guarantee shortcut


## View as parameter type
```rust
view vMovable { CPosition, CPhysic }
extend vMovable fn move(mut self, ref new_pos: xyz_pos, val vel: f32) {
  self.CPosition = CPosition{.x= new_pos.x, .y= new_pos.y, .z= new_pos.z}
  self.CPhysic.vel = vel
}

form Car { use CPosition, use CPhysic }

var my_car: Car
(my_car as vMovable).move({.x= 10}, 100)
```

> Tips: use views to extend some cross-facet behaviour without specific form context

calling
```rust
player.move((10.0, 20.0, 30.0), 5.0) // will check if player is vMovable compile time compatible
vMovable::move(player, (10.0, 20.0, 30.0), 5.0) // explicit move call from vMovable extension, will check if player is vMovable compile time compatible
```

> For more information about `form`, check [form](Language-SFM-Form)

