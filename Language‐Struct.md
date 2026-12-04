# Overview

A `struct` defines a type composed of fields and, optionally, other structures through the `using` declaration.

The `use` mechanism provides structural composition. A composed structure exposes the members of its components while retaining the ability to access and explicitly convert to each component.

Composition is resolved statically by the compiler.

The model is designed around the following principles:

- Structures are composed without inheritance.
- Composition is static and deterministic.
- Components can be accessed through their exposed members.
- Explicit conversions to components are supported.
- Nested compositions are flattened into an effective composition.
- Duplicate components are merged.
- Member-name collisions are prohibited.
- Pattern matching can recognize the structural composition of a type.
- Generic code can be statically resolved and specialized according to the composition.

# Struct Declaration

**EBNF**
```ebnf
struct_declaration =
    name, "::", "struct", "{",
        { struct_member },
    "}" ;

struct_member =
      field_declaration
    | using_declaration ;
```

A structure can contain ordinary fields and composed components.

## Example

```rust
struct Position {
    val x: f32
    val y: f32
}

struct Velocity {
    val dx: f32
    val dy: f32
}

struct Entity {
    use position: Position
    use velocity: Velocity
    val id: u32
}
```

`Entity` is composed of `Position` and `Velocity`, in addition to its own `id` field.

The compiler recognizes the component composition of `Entity` as:

```text
Entity
 ├── Position
 ├── Velocity
 └── id: u32
```

# Using Declaration

## Overview

The `using` declaration introduces a component into the composition of a structure.

The compiler treats the declared component as part of the composed structure, rather than as a simple namespace import.

A component introduced through `using` provides:

- Structural composition.
- Member exposure.
- Explicit conversion to the component type.
- Structural matching for compile-time pattern matching.

**EBNF**
```ebnf
using_declaration =
    "use",
    [ using_filter ],
    [ name, ":" ],
    type ;

using_filter =
      "only", "(", name_list, ")"
    | "except", "(", name_list, ")" ;
```

The exact placement of the filter and component name follows the language's declaration grammar.

## Example

```rust
struct Transform {
    val position: Position
    val rotation: Rotation
}

struct Entity {
    use transform: Transform
    val health: f32
}
```

The effective composition of `Entity` includes `Position`, `Rotation` and the `health` field.

## Member Access

### Direct Access

Members exposed by a component can be accessed directly through the composed structure.

```rust
entity.position.x = 10
entity.rotation.angle = 90
```

When a member is exposed without a conflicting name, it can also be accessed directly:

```rust
entity.x = 10
```

Direct member access does not require an explicit conversion to the component.

### Qualified Access

The component remains accessible through its declared component name.

```rust
entity.transform.position.x = 10
```

Qualified access is useful when the programmer wants to make the composition path explicit.

## Using Filters

The `using` declaration supports `only` and `except` filters.

These filters control the members exposed by a component.

They do not remove the component from the structural composition.

### Only

`only` restricts member exposure to the specified names.

```rust
struct Entity {
    using only(x, y) position: Position
}
```

Only `x` and `y` are exposed through the containing structure.

Other members remain accessible through the qualified component.

## Except

`except` excludes the specified members from direct exposure.

```rust
struct Entity {
    using except(x, y) position: Position
}
```

The members `x` and `y` are not exposed directly.

They remain accessible through the component:

```rust
entity.position.x
entity.position.y
```

## Composition and Visibility

The component remains part of the composition regardless of its exposure filter.

For example:

```rust
struct Entity {
    use except(x, y) position: Position
}
```

`Entity` still structurally contains `Position`.

A structural pattern matching for `Position` can therefore match `Entity`, even though `x` and `y` are excluded from direct member exposure.

# Structural Composition

## Overview

Composition is transitive.

When a structure composes another structure, the components of the nested structure are included in the effective composition.

The compiler computes the effective composition statically.

## Example

```rust
struct Transform {
    use position: Position
    use rotation: Rotation
}

struct Character {
    use transform: Transform
    use health: Health
}
```

The effective composition of `Character` is:

```text
Character
 ├── Position
 ├── Rotation
 └── Health
```

The intermediate `Transform` composition does not prevent the compiler from recognizing its underlying components.

## Flattening

The effective composition is flattened.

The nesting used to declare a structure does not change the structural matching of its components.

This allows components to be organized into reusable structures without introducing additional matching constraints.

# Duplicate Components

## Overview

A component type can occur only once in the effective composition.

When the same component is reached through multiple composition paths, the compiler merges the duplicate occurrences into a single component.

### Example

```rust
struct A {
    use position: Position
}

struct B {
    use position: Position
}

struct C {
    use a: A
    use b: B
}
```

The effective composition of `C` contains one `Position` component.

```text
C
 └── Position
```

The component is not duplicated merely because it is reachable through two different paths.

Duplicate merging is based on component type identity.

Structs with different types are not merged merely because their fields have identical names or types.

## Member Name Collisions

### Overview

Member-name collisions are prohibited in the effective composition.

If two distinct components expose a member with the same name, the composition is invalid.

The compiler reports a compilation error.

The language does not resolve such collisions by selecting a component implicitly.

### Example

```rust
struct Position {
    val x: f32
}

struct Size {
    val x: f32
}

struct Entity {
    use position: Position
    use size: Size
}
```

The composition is invalid because both components expose `x`.

## Resolving Collisions

The collision can be resolved using `only` or `except`.

```rust
struct Entity {
    using position: Position
    using except(x) size: Size
}
```

The `x` member from `Size` is no longer directly exposed.

The component remains present and can still be accessed through its qualified name.

# Explicit Component Conversion

## Overview

A composed structure can be explicitly converted to one of its components.

Conversions are explicit by design.

The conversion produces a value of the component type.

Implicit conversion to a component is not performed.

### Example

```rust
struct Position {
    val x: f32
    val y: f32
}

struct Entity {
    use position: Position
    val health: f32
}
```

An explicit conversion can be used to obtain a `Position` value from an `Entity`.

The conversion is governed by the language's ordinary value-conversion semantics.

The component is not implicitly substituted for the containing structure.

# Structural Pattern Matching

## Overview

The language's pattern matching supports patterns based on the structural composition of a type.

A structural pattern identifies the presence of components in the effective composition.

The compiler resolves structural patterns statically whenever the type is known.

Structural matching does not depend on member exposure filters.

### Example

```rust
struct Position {
    val x: f32
    val y: f32
}

struct Velocity {
    val dx: f32
    val dy: f32
}

struct Entity {
    use position: Position
    use velocity: Velocity
}
```

A function can match the composition of its argument:

```rust
fn update<T>(mut entity: T, val dt: f32) {
    match entity {
        mut pos as Position, ref vel as Velocity => {
            pos.x += vel.dx * dt
            pos.y += vel.dy * dt
        }
        mut pos as Position => {
            pos.x += 0
            pos.y += 0
        }
    }
}
```

When `T` is known at compile time, the compiler can resolve the applicable pattern.

Unmatched or ambiguous structural patterns are subject to compile-time diagnostics according to the language's matching rules.

# Generic Specialization

Structural matching can be used with generic functions.

When the concrete type of a generic parameter is known, the compiler can resolve the structural composition and specialize the function.

```rust
fn update(mut entity: T, val dt: f32) {
    match entity {
        mut pos as Position, ref vel as Velocity => {
            // Specialized behavior
        }
        mut pos as Position => {
            // Alternative behavior
        }
    }
}
```

For a type containing both `Position` and `Velocity`, the compiler can statically select the corresponding branch.

This mechanism allows structural polymorphism without requiring dynamic dispatch.

# Design Principles

The struct composition model is based on the following principles:

- Composition is explicit.
- Composition is static.
- Composition is transitive.
- Effective compositions are flattened.
- Duplicate component types are merged.
- Exposed member names must be unique.
- `only` and `except` control visibility, not component presence.
- Component conversions are explicit and produce values.
- Structural pattern matching is resolved at compile time whenever possible.
- Generic functions can be specialized according to their structural composition.

The model provides structural composition and compile-time polymorphism using the ordinary type system.