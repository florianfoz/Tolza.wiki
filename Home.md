# Tolza


**A systems programming language built around explicit memory, static composition, and predictable behavior.**

A hybrid-level programming language designed to emphasize safety and simplicity through innovative syntax and paradigms.

This project has been under design and experimentation since 2024.  
The public repository reflects the current implementation.

Tolza is currently in an experimental stage and should be considered a work in progress.

Tolza is a next-generation programming language. Inspired by modern systems programming practices and component-oriented architectures, Tolza enables developers to write efficient, maintainable, and scalable code with minimal boilerplate and minimal undefined behaviour through memory and code logic.


# About This Wiki

This wiki covers three main areas:

- **Language Specification** — Language rules, syntax, and core semantics.
- **Toolchain** — Toolchain behavior, usage, and configuration.
- **Compiler** — Compiler architecture, implementation details, and development.

## Repository structure

- [Manifest](https://github.com/florianfoz/Tolza/blob/main/MANIFEST.md) - Language design and core concepts
- [Compiler](https://github.com/florianfoz/Tolza/blob/main/compiler) - Compiler implementation
- [Toolchain](https://github.com/florianfoz/Tolza/blob/main/toolchain) - Compiler toolchain 
- [Common](https://github.com/florianfoz/Tolza/blob/main/common) - Some shared features between the compiler and the toolchain
- [Utils](https://github.com/florianfoz/Tolza/blob/main/bash_utils) - Development tools


## Copiler Status
![Compiler](https://img.shields.io/badge/Compiler-Work_in_progress-brightgreen)</br>
![Compilation_Pipeline](https://img.shields.io/badge/Compilation_Pipeline-Done-darkgreen)
![Lexer](https://img.shields.io/badge/Lexer-Done-darkgreen)
![Preprocessor](https://img.shields.io/badge/Preprocessor-Done-darkgreen)
![Parser](https://img.shields.io/badge/Parser-Work_in_progress-brightgreen)
![EMBinder](https://img.shields.io/badge/EMBinder-Done-darkgreen)
![Exporter](https://img.shields.io/badge/Exporter-Done-darkgreen)
![ResolverSymbol](https://img.shields.io/badge/Resolver_Symbol-Work_in_progress-brightgreen)
![ResolverType](https://img.shields.io/badge/Resolver_Type-Work_in_progress-brightgreen)
![ResolverSemantic](https://img.shields.io/badge/Resolver_Semantic-Work_in_progress-brightgreen)
![LLVMGeneration](https://img.shields.io/badge/LLVM_Generation-Work_in_progress-brightgreen)</br>
## Tools Status
![Highlighter](https://img.shields.io/badge/Highlighter-Done-darkgreen)
![Snippet](https://img.shields.io/badge/Snippet-Done-darkgreen)
![Compilation_Dot](https://img.shields.io/badge/Compilation_debug_dot_graph-Done-darkgreen)

## Dependencies
This project uses the following open-source libraries:

- https://json.nlohmann.me – for reading and writing JSON syntax.
- https://github.com/marzer/tomlplusplus - for reading and writing toml syntax.
- https://github.com/CLIUtils/CLI11 - for CLI commands.


> Thanks to the authors for their excellent open-source work!</br>
> header-only, no installation required

# License

The source code is licensed under the [Apache License 2.0](../blob/main/LICENSE).

# Inspiration
- [Rust](https://rust-lang.org) 
- [C](https://www.c-language.org) 
- [C++](https://cplusplus.com) 
- [Python](https://www.python.org) 
- [COBOL](https://developer.ibm.com/languages/cobol) 
- [FORTAN](https://fortran-lang.org) 
- [Lisp](https://lisp-lang.org) 
- [Zen-C](https://www.zenc-lang.org) 
- [Haskell](https://www.haskell.org)

The Zen-C programming language demonstrates a clear commitment to modernizing C, offering a safer language that aligns with modern programming practices. We are following the progress of this project with great interest, as it shares some of the goals we are pursuing in our own language.
