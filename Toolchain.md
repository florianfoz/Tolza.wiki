# Toolchain Architecture
Tolza's toolchain provides the command-line interface and project-level utilities used to interact with the compiler. It is written in C++ and separates command-line handling, command implementations, and core toolchain logic into dedicated components.  Its purpose is to provide a unified interface for building, checking, auditing, and managing Tolza projects.
# Overview  
The toolchain acts as the entry point for common development workflows. It coordinates user commands and delegates their execution to specialized command handlers.  Its main responsibilities include: 
 - **Command-line interface** — Parse arguments and dispatch commands.
 - **Build management** — Coordinate compilation workflows.
 - **Project validation** — Check source code and project configuration.
 - **Auditing** — Provide project or compilation audit functionality.
 - **Package management** — Handle package-related operations.
 - **Workspace management** — Handle workspace-level operations.
 - **Compiler integration** — Interface with the Tolza compiler.
# Features  
The source tree defines the following command modules: 
 - **`build`** — Handles build operations.
 - **`check`** — Provides checking and validation operations.
 - **`audit`** — Handles auditing operations.
 - **`compiler`** — Provides compiler-related commands.
 - **`package`** — Handles package operations.
 - **`workspace`** — Handles workspace-related operations.  The exact behavior, available options, and maturity of each command depend on its implementation.

# Architecture  
The toolchain is organized around three main layers:  
1. **Entry point and command parsing** — Initialize the executable and interpret command-line arguments. 
2. **Command dispatch and execution** — Route commands to their dedicated handlers. 
3. **Core operations** — Coordinate compiler integration and project-level workflows.  This separation keeps command-specific behavior independent from the central command-line infrastructure and makes individual commands easier to maintain and extend.
# Design Goals  
The toolchain aims to provide: 
 - **A unified CLI** for common development workflows.
 - **Modular commands** with dedicated implementations.
 - **Clear separation of concerns** between parsing, dispatch, and execution.
 - **Compiler integration** through a consistent command interface.
 - **Extensibility** as Tolza's build system and project management capabilities evolve.  

Tolza's toolchain is under active development. Its command syntax, behavior, and supported workflows may change as the project matures.
