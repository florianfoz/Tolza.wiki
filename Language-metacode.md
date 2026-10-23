
metaprogrammation is a compilation time behaviour designed to add some information to the compiler, change the ast from compile time expressions, macros, and for code reflexion

# meta statement
Meta statements are bultin macro designed to modify the ast from compilation time conditions

> use the symbol `#` to indicate a meta statement

> they can be used in global scope and local scopes

| statement | syntax | effect |
|-|-|-|
| if | `#if <compiletime cond> {...} #elif {...} #else {...}` | Only code inside the valid branch will remain in the final AST after compile-time evaluation |
| for | `#for i in <range/collection/enum/union> {}` | will duplicate code inside his scope, the index/element can be used to inject token inside the scope. Can iterate on enum and union. A meta loop variable is a compile-time symbol bound to a compile-time value |
| match | `#match <compiletime expr> {}` | only code inside the valid case will be parsed |

> condition can be a defined macro

> for index/item interpolation : use string like interpolation `${i}` next to the identifier to parse with e.g. `fn myfunction_${T}() ; var _local_${T}_result = ...`

# meta expression as reflection
Meta expressions are defined at compilation time, consider as reflection

> Note: the `const` variables are evaluated at compile time

Use the access symbol `\` to access to the reflected data (ast info)

There is some builtin 
| expression | syntax | effect |
|-|-|-|
| size | `item\size` | returns the memory size of the item variable/definition/type... |
| typeof | `item\type` | returns the type of the expression |
| name | `item\name` | returns the symbolic name of the node: variable/field/definition/identifier/type... |

> see [Reflection](reflection)

# meta declaration
Consider as compiler helper ans tips. Resolvers (type/symbol/semantic) will use them to check the user intention declared thought his meta declarations. 

> Use the keyword `#` to indicate a meta declaration

> Meta declarations can be accumulates on same line or next lines

## behavior
If the new line don't have `#`, the metacode is no longer cumulative
```
# const
# extern

fn function<T>(a: T) -> i32 {...}
```

> for more elaborated behavior, use macros

Explanation: 
- The function will only be generic and not exported and not promise const because an new line without `#` separate them

**e.g.**
```rust
# const
fn functionOnThreads() {}

# align 8
facet City {
  code: i32 = 0,
  name: str = "",
}

# const 
fn sum() {} 
```

Cumulative metacode can be in a unique line:
```rust
# const # extern
fn sum() {}
```

## macro

> For more information about `macro`, check [macro](Language-macro)

# Scoped Metacode
The replication of the metacode is permitted by:
- `# {...}` metacode scope 
- `# name {...}` named metacode scope

>The scope is the end of the metacode block influence

It's possible to filter metacode parent/child scoping with:
- `# exclude` `# exclude all` -> disable all parent scopes
- `# exclude name` -> disable the named parent scope

> Note: Scopes are not interdependent, an exclusion of an specific scope disable only the named scope, the superiors or inferiors scopes will not be impacted.

**e.g.**
```rust
#if os == windows or os == linux {

# async
# {
export operations {
  fn add() {...}
  facet CMap_pos { 
    var lat: i32 = 0
    var long: i32 = 0 
  }

  form THouse {
    use CMap_pos
  }

  rule get_map_pos -> (lat: i32, long: i32) {
    CMap_pos(pos) {
      return pos.lat, pos.long    
    } 
  }
  
  #if os == linux {
    fn lin_convert_pos(lat: i32, long: i32) { ... }
  } #elif os == windows {
    fn win_convert_pos(lat: i32, long: i32) { ... }
  } #elif other { // compilation macro 
  ...
  }

  # exclude // meta scope excluded
  fn update_pos_ui() { ... }
}
} // end # scope
} // end #if os == windows or os == linux
```

# builtin declarations
## Script Target
| name | syntax | info
|-|-|-|
| author name | `# author "name"` | declare the script author. |
| title | `# title "name"` | declare the script title. |
| code version | `# version "0.0.0"` | script version. |
| description | `# description "text"` | provide a script description. |
| creation date | `# created "date"` | provide a creation date. |
| last update date| `# updated "date"` | provide a update date. |
| language version | `# language_version "0.0.0"` | code language version. |
| encodign script | `# encoding "UTF-8"` | file encoding. |
| license | `# license ""` | |
| contributors | `# contributors ""` | | 
| contact | `# contact ""` | |
| copyright| `# copyright ""` | |
| wiki | `# wiki ""` | |
| documentation | `# doc ""` | |
| operating rule used | `# os ""` | |

## Function / Lambda Target (`fn`, `lam`)
| name | syntax | info 
|-|-|-|
| asynchrone execution | `# async` | mark the function as asynchronous. |
| parallel execution | `# parallel` | mark the function for parallel execution. |
| pure function | `# pure` | the function has no side-effects. |
| timeout execution (async) | `# timeout seconds` | maximum execution time. |
| inline | `# inline` | suggest compiler inlining. |
| unit test | `# test` | the function is a unit test. |
| for performance | `# benchmark` | the function is for performance benchmarking. |

## Form Target
| name | syntax | info 
|-|-|-|
|  | `# align N` | enforce memory alignment (e.g. `# align(8)`). |
|  | `# serializable` | allow automatic serialization. |

## Enum Target
| name | syntax | info 
|-|-|-|
|  | `# repr(type)` | define underlying representation (e.g. `i8`, `u32`). |
