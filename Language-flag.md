> Use `flag` keyword to declare a flag

Flag is a optimized named bits, max 255 elements, use only 8 bits.

**EBNF**
```ebnf
flag = "flag", name, "{",
  {flag_list}
"}", [";"];
flag_list = flag_member, {",", flag_member}, [","];
flag_member = name, ["=", literal_byte];
```
**e.g.**
```rust
flag FFileMode {
  Read, Write, Read_Write, Lock
}
```

A flag can specify explicit byte value for each elements

Explicit byte
```rust
flag FFileMode {
  Read = 0x0, Write = 0x1, Read_Write = 0x2, Lock = 0x3
}
```

> bit enum type can be explicit cast with bytes, integrals : `0x1 as FFileMode` or `1 as FFileMode` => return FFileMode::Write

