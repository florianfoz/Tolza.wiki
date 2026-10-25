Modules are namespace and script interface representation.

There are two types of modules:
- inline module: `mod <name> {...}`
- file module: `my_script.tlz`

**EBNF**
```ebnf
inline_module = "mod", name, "{", code, "}";
```

module access:
```ebnf
module_access = anchor, naming ;
naming = name, {"::", name} ;
anchor = "::" | "super" | "self"; 
```

# Access logic

Access resolution order:
1. lexical scope
2. file scope
3. cross-file scope

**Lexical scope:**
- Private to the block where it is defined
- Accessible only within its own sub-scopes
- Cannot be accessed from outside its lexical boundary

**File scope:**
- Accessible anywhere within the same file module
- Access often requires explicit path resolution (e.g. `a::b::c`)
- Not visible outside the file unless explicitly exported

**Cross-file scope:**
- Represents visibility between file modules
- Only exported members are visible across files
- Non-exported members are never reachable from other files

# General rule

Almost all members are file scope by default.

To enforce file-scope members to become lexical-scope members, use: `# private`

# Inline module

Inline modules are classic namespaces.
They are file scope by default.
Modules names are in a different namespace of values and types.

**Usage:**
- namespace creation: `mod name {...}`
- namespace access: `My_Namespace::my_function`

## Access rules

| access type | definition | example | mode |
|-|-|-|-|
| vertical ascending | parent module accessing child elements | `fn z() { a::x() }` | explicit only        |
| vertical descending | child accessing parent or sibling modules | `fn x() { b::z() }` | explicit only |
| horizontal | sibling-to-sibling access (are in same module) | `fn x() { y() }` | explicit or relative |

Unqualified identifiers are resolved only within:
1. lexical scope
2. current module scope

They MUST NOT resolve to parent, sibling, or cross-file modules implicitly.


## Special access

| mode   | syntax                         | info                          |
|--------|--------------------------------|-------------------------------|
| root   | `::my_module::my_fn()`         | resolves from root scope      |
| self   | `my_sub_module::my_fn()` | resolves from current scope   |
| parent | `super::my_module::my_fn()`    | resolves from parent scope    |

## Module alias

You can simplify module access:
```rust
mod fs = core::filerule
```
**Usage:**
```rust
fs::path
```

Module aliases are file scope.

# File module

All files are file modules.

Only exported file members are cross-file scope.

## Export file

To expose a file module, define a unique export scope:
**EBNF**
```ebnf
export = "export", "{", code, "}";
```
This is the file interface.

**Rules:**
- Cross-file scope is strictly derived from the export block
- Only file-scope members can be exported
- Lexical-scope members are never exported (including import results)

## Import file

To use other file code you must indicate explicitly a importation:
**EBNF**
```ebnf
import = "import", [source, "::"], module_access, [items], ["as", alias] ;
items = "::", "{", name, {",", name}, [","] "}" ;
source = "std" | "src" | "pkg" | "bind" ;
alias = name | "::";
```
It will make a shortcut in the current scope 

special path prefix:
- `std::` search on standard library
- `src::` search on the root of the project source (filerule structure)
- `pkg::` search on packages installed
- `bind::` search on bindings
- none search first on relative file (filerule structure)
  - then try other path -> src -> std -> pkg -> bind

**Alias**
- no alias means the filename by default
- an alias will replace the filename
- an root alias "::" will remove the module name then insert all symbols inside the scope of the importation 

**Rules:**
- Import is lexical scope only
- Import remains private even inside export scope
- Imports can reference:
  - file modules
  - inline modules
  - specific elements

**Examples:**
Import module
```rust
import std::math::scientific as sci

fn sin() {
  return sci::sin(10)
}
```

Import items
```rust
import std::math::{ foo, cos, sin }
import std::math::scientific::{ foo, cos, sin } as sci
import std::random::{linear_random} as {lrand}

fn main() {
  let result = math::cos(10)
  let w = lrand(1)
  let a = sci::foo(10)
}
```

**Note:**
A path import can resolve to:
- a sub file module
- an inline module
depending on parent module structure

## Export imported file

To expose an imported module.

**EBNF**
```ebnf
reexport = "reexport", [source, "::"], module_access, [items], ["as", alias] ;
```

> Trick: it's like a export import of module

**Rules:**
- reexport is file scope
- it can be included in export { ... }
- it exposes a sub file module as part of the current file interface

