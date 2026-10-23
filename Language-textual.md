formatted text literal:

**EBNF**
```ebnf
str_literal = (dq_string | sq_string), [type_suffix] ;

dq_string = '"', { ds_char }, '"' ;
sq_string = "'", { ss_char }, "'" ;

type_suffix = "c" | "cstr" | "str" | "t" | "text" ;

ds_char = src_char - '"' - line_terminator| esc_sequence | interpolation ;
ss_char = src_char - "'" - line_terminator | esc_sequence | intrepolation ;

interpolation = "${", expression, [":", format_string], "}" ;

esc_sequence = char_esc_sequence | "0" | hex_esc_char | unicode_esc_char ;

char_esc_sequence = s_esc_char | non_esc_char ;


s_esc_char = "'" | '"' | "\\" | "b" | "f" | "n" | "r" | "t" | "v" ;

hex_esc_char = "x", hex_digit, hex_digit ;

unicode_esc_char = "u", hex_digit, hex_digit, hex_digit, hex_digit | "u", "{", hex_digit, { hex_digit }, "}" ;

hex_digit = "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7"
         | "8" | "9" | "a" | "b" | "c" | "d" | "e" | "f"
         | "A" | "B" | "C" | "D" | "E" | "F" ;
```

**e.g.**
```rust
"text ${variable} and other ${variable}"
```
same as: `"text " + variable.str() + "and other" + variable.str()`

# Format Specifier

A format specifier defines how the result of an expression is formatted when converted to a string. It can control alignment, sign, numeric representation, padding, grouping, precision, and output type.

Format specifiers are inspired by the Python format specification mini-language and C# string formatting.

## Syntax

A format specifier can be used in a string interpolation:

```rust
"duration ${duration:.2f} s"
```

**EBNF**
```ebnf
format_string = [ [ fill ], align ],
                  [ sign ],
                  [ "#" ],
                  [ "0" ],
                  [ width ],
                  [ grouping_option ],
                  [ ".", precision ],
                  [ type ] ;

fill           = fill_char ;
align          = "<" | ">" | "=" | "^" ;
sign           = "+" | "-" | " " ;
width          = Digit, { Digit } ;
grouping_option = "," | "_" ;
Precision      = Digit, { Digit } ;
type           = "b" | "c" | "d"
               | "e" | "E"
               | "f" | "F"
               | "g" | "G"
               | "n" | "o"
               | "s" | "x" | "X"
               | "%" ;

digit          = "0" | "1" | "2" | "3" | "4"
               | "5" | "6" | "7" | "8" | "9" ;
```

`fill_char` represents a single Unicode character, except for characters reserved by the interpolation syntax. When `fill` is present, it must precede `align`.

All components are optional. An empty format specifier uses the default formatting behavior of the value's type.

## Components

### Fill and alignment

The fill character specifies which character is used to pad the formatted value. Alignment determines where the value is placed within the resulting field.

| Option | Description |
|-|-|
| `<` | Left-align the value. |
| `>` | Right-align the value. |
| `^` | Center-align the value. |
| `=` | Place padding after the sign and before the digits. |
| `Fill` | Specifies the padding character when combined with alignment. |

**e.g.**
```rust
${name:<10}
${name:>10}
${name:^10}
${name:*^10}
${value:0=+10d}
```

### Sign

The sign option controls how numeric signs are displayed.

| Option | Description |
|-|-|
| `+` | Always display the sign. |
| `-` | Display the sign only for negative values. |
| ` ` | Use a leading space for positive values and a minus sign for negative values. |

**e.g.**
```rust
${positive:+d}
${negative:-d}
${positive: d}
```

### Alternate form (`#`)

The alternate form requests a type-specific representation, such as a numeric base prefix.

**e.g.**
```rust
${value:#x}
${value:#o}
${value:#b}
```

For example, an integer formatted with `#x` includes the hexadecimal prefix `0x`.

### Zero padding (`0`)

The zero-padding flag pads numeric values with zeros to reach the specified minimum width. The sign, when present, precedes the padding zeros.

**e.g.**
```rust
${value:08d}
${value:+010d}
```

### Width

The width specifies the minimum number of characters in the formatted result. If the formatted value is shorter, it is padded according to the alignment and fill options. The width is a minimum, not a maximum.

**e.g.**
```rust
${value:8d}
${name:20s}
```

### Grouping option

The grouping option inserts separators into numeric representations.

| Option | Description |
|-|-|
| `,` | Group digits using commas. |
| `_` | Group digits using underscores. |

**e.g.**
```rust
${value:,d}
${value:_d}
${value:,.2f}
```

The actual grouping separator and grouping rules may depend on the language's locale configuration.

### Precision

Precision specifies the number of digits displayed after the decimal point for floating-point formats, or the number of significant digits for certain general formats. For strings, precision may specify the maximum number of characters.

**e.g.**
```rust
${value:.2f}
${value:.6g}
${name:.5s}
```

The interpretation of precision depends on the selected type.

### Type

The type determines how the value is represented.

| Type | Meaning |
|-|-|
| `b` | Binary integer. |
| `c` | Character represented by an integer code point. |
| `d` | Decimal integer. |
| `e`, `E` | Scientific notation. |
| `f`, `F` | Fixed-point notation. |
| `g`, `G` | General numeric representation. |
| `n` | Locale-aware numeric representation. |
| `o` | Octal integer. |
| `s` | String representation. |
| `x`, `X` | Lowercase or uppercase hexadecimal integer. |
| `%` | Percentage representation, multiplying the value by 100 and appending `%`. |

The supported types depend on the value's type. Applying an incompatible format specifier produces a formatting error.

## Examples

```rust
"Duration: ${duration:.2f} s"
"Progress: ${progress:.1%}"
"Count: ${count:08d}"
"Hexadecimal: ${value:#010x}"
"Name: ${name:*^20s}"
"Scientific: ${value:.3e}"
```

## Formatting rules

1. The expression is evaluated before formatting.
2. The format specifier is parsed according to the grammar above.
3. The value is formatted according to the selected options and type.
4. If no format specifier is provided, the value's default string representation is used.
5. If the format specifier is invalid or incompatible with the value, formatting fails with a formatting error.
6. Width and precision must be non-negative decimal integers.
7. Formatting must not modify the original value.

## Compatibility and extensions

This specification adopts the overall structure of Python's format specification mini-language. C#-style formatting can be supported through additional type-specific format strings, particularly for dates, times, currencies, and custom numeric patterns.

Such extensions should be defined separately to avoid ambiguity with the standard format specifier grammar.

# Format Conditional (experimental)
you can specify some reaction with a comparison from the expression returned value:
```
(<value>:"<return_text>", ...)
```
special comparison operator:
- other case `_:"<return_text>"`
- positive `+:"<return_text>"`
- negative `-:"<return_text>"`

In format string:
```
"Gender: ${lerp}:<format_conditional>"
```

**e.g.**
```rust
var messages = 3
"You have ${messages}:(0:"no messages",1:"one message",_:${messages} "messages")"
var gender = "F"
"${gender}:("F":"She is online", "M":"He is online", _:"online")"
var account_balance = -2.0f
"${balance}:(+:"no depts", -:"some depts")"
```
