# The Tolza Programming Language

Tolza is an experimental, statically typed systems programming language designed to provide explicit control over memory, predictable program behavior, and interoperability with C.

The language explores an alternative approach to systems programming by combining static typing, explicit memory management, capability-oriented design, and compile-time structural composition through the Structural Facet Model (SFM).

Tolza is under active development. Its syntax, semantics, and tooling may evolve as the language matures.

# Overview

Tolza aims to provide a foundation for writing low-level software while retaining strong compile-time guarantees.

But, the syntax and lib 

Its design emphasizes:

- **Static typing** — Types are checked at compile time to detect invalid operations before execution.
- **Explicit memory management** — The language does not rely on a garbage collector.
- **Memory and capability control** — Resource access and memory-related behavior are intended to remain explicit.
- **Structural composition** — The Structural Facet Model provides a compile-time approach to composing types and capabilities.
- **Systems programming** — The language targets software that benefits from low-level control and predictable runtime behavior.
- **C interoperability** — Tolza is designed to interface with existing C code and libraries.

## Low-Level Control, High-Level Expressiveness

Although Tolza is designed as a low-level language with explicit memory management, its goal is not to force developers to write low-level code everywhere. Its modern syntax, support for composition-oriented programming paradigms, and planned native language features and standard libraries are intended to make it comfortable to use for high-level application development as well.  

Tolza aims to combine direct control over system resources with an expressive and readable programming model. Its static type system, compile-time analysis, and type inference help detect errors and questionable practices early, while reducing unnecessary annotations and boilerplate. The language is designed to make intent clear through its syntax and semantics, allowing developers to focus on program logic rather than implementation details.  

Explicit memory management is not intended to mean constant manipulation of raw pointers. 

Tolza's capability model is designed to make memory access, resource usage, function parameters, and data transfers explicit through higher-level abstractions. Capabilities can be used to describe what a function may access or receive, and how data can be transferred between components, without requiring programmers to manipulate raw pointers directly for every operation.  

The objective is to bridge the gap between low-level control and high-level productivity: predictable resource management and strong compile-time guarantees, combined with concise code, clear abstractions, and a programming model that remains accessible as projects grow in complexity.

# Design Principles

## Static Type System

Tolza uses a static type system to validate programs during compilation. Type information is central to the compiler's analysis and determines which operations are valid.

The goal is to catch errors early and establish clear constraints on how values can be used.

## Explicit Memory Management

Tolza does not use a garbage collector. Memory management is part of the language's programming model rather than a background runtime service.

This design targets predictable resource usage and greater control over allocation and object lifetimes.

## Capability-Oriented Design

Tolza explores explicit control over capabilities and resource access. This approach aims to make the permissions and operations available to program components more deliberate.

The precise guarantees depend on the language constructs and rules implemented by the compiler.

## Structural Facet Model

The Structural Facet Model (SFM) is Tolza's approach to compile-time structural composition.

Rather than relying exclusively on conventional inheritance-based abstractions, SFM explores how types and their capabilities can be composed according to their structure.

SFM is a central part of Tolza's design and is intended to support static composition without requiring dynamic dispatch for every abstraction.

## C Interoperability

Tolza is designed to interoperate with C, allowing programs to work with existing libraries and systems software.

This interoperability is particularly relevant for low-level development, where access to established C APIs and native interfaces is important.

## Intended Use Cases

Tolza is designed to cover a broad range of software development, from low-level systems programming to high-level application development. Although it provides explicit memory management and fine-grained control over system resources, its modern syntax, static analysis, type inference, and composition-oriented programming model aim to keep everyday development expressive, readable, and productive.

Potential application areas include:

- **Systems programming** — Operating system components, runtime infrastructure, and low-level utilities.
- **Native applications** — Command-line tools, desktop software, and standalone executables.
- **Libraries and interoperability** — Native libraries, C-compatible APIs, and integration with existing software ecosystems.
- **Performance-sensitive software** — Applications that benefit from predictable resource usage and direct control over execution.
- **Infrastructure and tooling** — Developer tools, build systems, compilers, and other foundational software.
- **High-level application development** — Larger applications built using abstractions, composition, native language features, and standard libraries.
- **Resource-sensitive software** — Programs that require explicit control over memory, resource lifetimes, and data access without relying on routine manipulation of raw pointers.

Tolza's objective is to avoid forcing developers to choose between low-level control and high-level expressiveness. Its type system, compile-time checks, inference mechanisms, and capability model are intended to make resource management safer and abstractions easier to use, while preserving control when it matters.

These application areas reflect the language's design goals. Actual suitability depends on the features, libraries, and tooling available in the current implementation.