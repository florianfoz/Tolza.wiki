the pattern matching can be used from a binding

> For more information about `bindings`, check [Binding](Language-binding) 

**EBNF**
```ebnf
pattern = pattern_elem, {",", pattern_elem} ;
pattern_elem = indicator | "_" | accessor ;
indicator = name | literal ;
accessor =  field, {".", field}, ":", indicator ;
```


> Exception: the `match` control flow dosen't need any target, because the matched value `match <val> {...}` is the target

# field accessor
When the pattern need to bind or compare on specific field, facet, use a accessor:
- `accessor = field, {".", field}, ":", indicator ;` access to a specific field

accessors need a explicit type context of struct targeted

> For more information about `struct`, check [Struct](Language-Struct)

# indicator
indicators permit to specify if the user want a binding or a inplace comparison:
- `ignore = "_";` ignore bind and comparison
- `bind = [mode], name ;` bind to the name with binding mode
- `comparison = literal ;` try a comparison `==` with the targered value and the literal

> A indicator can be used after a accessor

# examples
| pattern kind | e.g. | info |
|-|-|-|
| enum pattern | `ref [a, _, 10] as MyEnum::Elem in my_enum_val` | cast enum element and bind
| tuple pattern | `ref [a, _, 7, "hello"] in my_tuple` | 
| unpack tuple | `move [a, _, c] in my_tuple` |  
| struct pattern | `mut [name: name, id: 10] in player_id` |
| form as facet pattern | `mut [name: name, id: 10] as ID in player_1` |


