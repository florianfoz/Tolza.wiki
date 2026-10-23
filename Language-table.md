# Primitive tables
All primitive tables are fat pointers, there is also raw C table.

**EBNF**
```ebnf
table = "[", typename, ";", kind, "]";
kind = "_" | size | ".." | map_kind | tensor_kind ;
map_kind = typename, ";", (size | "_") ;
tensor_kind = size, ",", (tensor_dimensions | "_") ;
tensor_dimensions = size, {",", size} ;
```

**raw C table EBNF**
```ebnf
table = typename, "[", [size], "]";
```

***literal table EBNF**
```ebnf
literal = "[", {elements}, "]";
elements = items | map_items | tensor_dimensions | population ;
items = literal, {",", literal}, [","];
map_items map_item, {",", map_item}, [","];
map_item = key, ":", val ;
tensor_dimensions = items, {";", items}, ";";
```

| type | syntax | literal | info |
|-|-|-|-|
| static array | `[T ; N]` | `[ 1, 2, 3, 4 ]` (4 elements equals to 8) | compile time table size
| dynamic array | `[T ; _]` | `[ 1, 2, 3, 4 ]_` | dynamic table size
| static tensor | `[T ; N, N, ...]` | `[0,0,0;0,0,0;0,0,0]` | compile time dimension size
| dynamic tensor | `[T ; N, _]` | `[0,0,0;0,0,0;0,0,0]_` | dynamic dimension size
| slice | `[T ; ..]` | `ref'my_table[]` `mut'my_table[]` or standard literal array | view of any table
| static map | `[T: U ; N]` | `[a: 0, b: 1, ...]` | 
| dynamic map | `[T: U ; _]` | `[a: 0, b: 1, ...]_` | 
| C static array | `T[N]` | val value: T[N] = [1, 2, ...] | C convention, changed to pointer at first element |
| C incomplete array | `T[]` | val value: T[] = [1, 2, ...] | C convention, changed to pointer at first element |

## Primitive table fields
Access to any table field by the reflection operator `\` like `my_table\size` 
table overhead structures are designed by the same order

| table | `'data` | `'size` | `'capa` |
|-|-|-|-|
| static array | `ptr'T` | `usize` array | NO |
| dynamic array | `ptr'T` | `usize` array | `usize` array |
| static tensor | `ptr'T` |  `usize` dimension | NO |
| dynamic tensor | `ptr'T` | `usize` dimension | `usize` dimension |

> e.g. get tensor 3rd sub table capacity  `my_dy_tensor'data'at(2)` for the `'at()` syntax, check ![Pointer Operations](#pointer-operations)

> e.g. get tensor dimension size `my_tensor'size`,

## raw C table
C tables follows all C convention for the full interoperability.
- a c table is a pointer to the first table element.
- a c table dosen't contain the size

> A raw C table can't be used as variable, it's only for any parameters of lib wrapper in c language.

> Tips: use the `addr` operator on the first tolza table element access like `addr'my_table[0]` to put a tolza table as a c table pointer to the first element.

# Table Population
when you create a table instance `[ a, b, ... ]` you can avoid the explicit value affectation and use an table population syntax to put in table literal!

**EBNF**
```ebnf
population = "[", populators, "]";
populators = item_pop | map_pop | tensor_dimension ;
item_pop = (range | binding), "=>", each_expr ;
map_pop = (range | binding), "=>", each_key_expr, ":", each_val_expression ;
tensor_dimension = tensor_ranges, "=>", each_expr ;
tensor_ranges = (range | binding), {",", (range | binding)}
```

| type | e.g. | explicit form | info |
|-|-|-|-|-|
| table population `[ 0..3 => 5 ]`,<br> `[ 0..3 => rand::uniform() ]` | `[ 5, 5, 5 ]`,<br> `[ 0.25f, 0.777f, 0.05f ]` | the most simple case |
| table population index relative | `[ val i in 0..3 => i + 10 ]` | `[ 10, 11, 12 ]` | useful for position aware in population | 
| map population index relative | `[ val i in 0..3 => i: number_text[i] ]` | `[ 0: "zero", 1: "one", 2; "two" ]` |  | 
| tensor population | `[ val i in 0..3, val j in 0..3 => i + j + 10 ]` | `[10,11,12;11,12,13]` | a good level of abstraction |


To use a binding in table population, there is some restrictions:
- only three mods permitted: `val`, `ref`, `mut`.
- mandatory target specifier on a range type.
- additional condition prohibied.


> For more information about `binding`, check [binding](Language-binding)

# Range
Borned with a start integral, end integral.

Ranges can be use to extract slice from collection.

**EBNF**
```ebnf
range = [start], "..", [end] | [start], "..=", end ;
```

There some different ranges:
| range type | syntax | info |
|-|-|-|
| range end exclude | `0..10` | will go from 0 to 9 |
| range end include | `0..=10` | will go from 0 to 10 |
| range all | `collection[..]` | will return the collection, not very useful there |
| range from 0 | `..11` | will go from 0 or the start of the collection to the 10th index (so 11 elements slice) |
| range to max | `5..` | will go from 5 to the end of the collection or the max value `s64` |

# Slice
Returns a view according to specified range, can be mutable and immutable.

**Slice instance EBNF**
```ebnf
slice instance = "new", mode, "'", target_collection, "[", range_expr, "]";
mode = "ref" | "mut";
```

slice body
basically a fat pointer
```
slice { first_elem: ptr'T, length: usize }
```


