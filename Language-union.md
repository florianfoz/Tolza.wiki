Use `union` keyword to declare a union

Union is similar to an C union, so a non discriminant container payload (size of the bigger type).

Union will consider the data as a type from the index in the input then output in the discretion of the user, no indexation or flag used to determine wich type is active.

**EBNF**
```ebnf
union = "union", name, "{", elements, "}" ;
elements = elem, {",", elem}, [","] ;
elem = name, ":", type ;
```
e.g.
```rust
union UNumber {
  i: isize,
  f: fsize,
}
```

> Note: Useful for C interop

