# Primitives
| type | syntax | literal | size |
|-|-|-|-|
| boolean | `bool` | `true` `false` | 1 bit (but 8 bit aligned) |
| binary | `bsize` `b8`-`b128` | `0b10010010` `0x0F` `0b64` | 8-128 bits |
| integral | `isize` `s8`-`s128` | `0` `-1` `1s` `10s32` default integral | 8-128 bits |
| unsigned | `usize` `u8`-`u128` | `1u` `10u64` | 8-128 bits |
| floating (floatting-point) | `fsize` `f32`-`f128` | `0.0` `.0` `-1.0f` `10f64` default point | 32-128 bits |
| decimal (fixed-point) | `d` `dT` `d32`-`d128` | `200.45d` `10d32` | 32-128 bits, rule format : N.N for N = T_size / 2 |
| unsigned decimal | `udT` `ud32`-`ud128` | `200.45ud` `10ud32` | 32-128 bits, .N for N = T_size / 2 |
| no type | `u0` |  | 
| cunei | `cune` | `"a"cune` `"a"cu` default one character | 8 bits textual storage, can be partial codepoint or simple ascii character |
| string | `str` | `"hello"s` `"hello"str` default literal text | fat pointer `{ data: ptr'cune, size: s32 }` null terminated, i/o encoding dependent  |
| C string | `cstr` | `"hello"cstr` `"hello"c` | raw pointer `ptr'cune` , null terminated : C convention |
| rune | `rune` | `"⚜"rune` `"⚜"r` `"⚜"` | 32 bits : 1 code point, encoding utf32  |                   
| text | `text` | `"hello"t` `"world"` | fat pointer `{ data: ptr'rune, size: s32 }`, encoding utf32 |
| opaque ptr | `ptr'u0` `ptr'opaque` |  | bsize bit |
| function prototype | `fn()->()` | `fn(val s32, val s32)->(s32)` | |

**EBNF**
```ebnf 
primitive = bool | numeric | no_type | textual | ptr | proto ;
bool = "bool" ;
numeric = ("b" | "s" | "u"), ("8" | "16" | "32" | "64" | "128" | "size") 
        | "f", ("16" | "32" | "64" | "80" | "128" | "size") | "bf16" |
        | ("d" | "ud"), (size | "32" | "64" | "128" | "size") ;
no_type = "u0" | "opaque" ;
textual = "cune" | "rune" | "cstr" | "str" | "text" ;
ptr = "ptr'", type ;
proto = "fn(", param_types, ")->(", type, ")" ;
param_types = param_type, {",", param_type} ;
param_type = mode, type | mode, name, ":", type ;
mode = "val" | "ref" | "mut" | "addr" ;
```

# Literal strings

> For more information about `string interpolation`, check [textual](Language-textual)

Literal type annotation
| type | syntax | position | info |
|-|-|-|-|
| literal string | `"my string"` | none | default string, returns `str` type (`{ ptr'cune, s32 }`) |
| literal c string | `"my c string"c` | suffix | c convention string, returns `cstr` type (`ptr'cune`) |
| literal text string | `"my text string"t` | suffix | explicit utf32, returns `text` type (`{ ptr'rune, s32 }`) |

Literal reading mode
| mode | syntax | position | info |
|-|-|-|-|
| partial raw literal | `r"C:my\windows\path"` | prefix | disable escape, can't read `"` character |
| total raw literal | `r'my "particular" string"'` | prefix and suffix | disable escape and can read `"` character, can't read `'` |
| multiline literal | `"""`</br>`  my multiline`</br>`  and aligned`</br>`  string`</br>`"""` | prefix and suffix | enable escape, can read `"` or `""` character, not `"""`, read start on the first line after `"""`, read end on the line last line before `"""` |
| raw multiline literal | `r"""`</br>`  my multiline`</br>`  and aligned`</br>`  string`</br>`"""` | prefix and suffix | disable escape, can read `"` or `""` character, not `"""`, read start on the first line after `"""`, read end on the line last line before `"""` |

> Note: Literal type annotation and literal reading mode are cumulative on the same literal

# Complex

> For more information about `enumerator`, check [enumerator](Language-enumerator)
> For more information about `flag`, check [flag](Language-flag)
> For more information about `union`, check [union](Language-union)
> For more information about `generic`, check [generic](Language-generic)
> For more information about `facet`, check [facet](Language-facet)
> For more information about `view`, check [view](Language-view)
> For more information about `form`, check [form](Language-form)

## Implicit Cast
no memory loss allowed 

|      type      |                   cast to                 |
|-|-|
| numeric        | (d/s/u) size 8 -> size 16 -> size 32 -> size 64 -> size 128. (d/s/u) size are api dependent |
| numeric        | numeric -> floating                      |
| floating       | (f) size 16 -> size 32 -> size 64 -> size 128. (f) size is api dependent |
| decimal        | inferior decimal -> superior decimal      |
| cunei          | `cune` -> `rune` ascii -> utf32 |
| str            | `str` -> `text` place every str ascii on last utf32 byte (Big endian) |
| text           | `text` -> `str` place every utf32 4 bytes (Big endian) on every str ascii (except for the ascii compatible characters) 

> note a casting with binary is always a reinterpret cast 

## Forbid/Allow implicit cast
```rust
  let a: s32 = 10
  var c: s64 = a // compilation error
  var d: s64 = a as s64 // no compilation error
```

> For more information about `variable type inference`, check [variable](Language-variable)


# Type Modifier
There is 6 main type modifiers:
| modifier | syntax | info
|-|-|-|
| constant | `$` | cannot be modified |
| optional | `?` | Some or None |
| volatile | `!` | value can be modified by the hardware, avoid optimization | 

**EBNF**
```ebnf
type = [modifier], type, [modifier] | [modifier], pointer;
modifiers = modifier, {modifier} ;
modifier = "$" | "?" | "!" ;
```

Exception: pointer "ptr'" can only have modifiers at the left.

> Note: `$` `?` `!` are cumulatives : `s32?!`-> optional s32 with volatile possibility 

Placement e.g.
| syntax | info |
|-|-|
| `s32?` | `s32` is optional `?`
| `Vec<s32$>?` | `Vec` is optional `?`, `s32` is constant `$`
| `[s32?; _]$` | Dynamic table is constant `$`, `s32` is optional `?`
| `ptr'[s32; _]` | Raw pointer on dynamic table of `s32`
| `$ptr'[s32; _]` | Constant raw pointer on dynamic table of `s32`
| `[uptr's32; _]` | dynamic table of unique pointer on `s32` 

# Type Alias
designed to reuse specific type construction

**EBNF**
```ebnf
typealias = "type", name, "=", type ;
```

# Cast
| type | syntax | note
|-|-|-|
| static cast | `as` | always successful |
| safe cast | `as?` | optional return `T?` |
| reinterpret cast | `as!` | getelementptr on speficied type 


# Capability specifier
Capabilities on type are specified by the prefix `ref` or `mut`

Capability type specifier is designed to refine the borrowings on complex types.

Do not use to simulate a capability on variable, param, field, ... 

> The language use explicit capability instruction on variables, params, fields etc...

**good use**
```rust
var my_tuple: (mut s32, ref str, f64) = ...
```
**good use**
```rust
// constant list (do not change the list) of mutable items 
// param passmode set to mutable because items are mutable but the list stay constant
fn update_players_stats(mut players: $[mut Players]) 
```

**bad use**
```rust
var origin = 10
val m: mut s32 = origin // illegal pseudo capability
// use capability instruction: mut m = origin
```

**bad use**
```rust
facet my_facet {
  val ID: s32
  val data: mut PlayerData
}
// illegal pseudo capability
// use capability field: mut data: PlayerData 
```

