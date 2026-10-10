# Toolchain Architecture
Tolza's toolchain provides the command-line interface and project-level utilities used to interact with the compiler. It is written in C++ and separates command-line handling, command implementations, and core toolchain logic into dedicated components.  Its purpose is to provide a unified interface for building, checking, auditing, and managing Tolza projects.
## Overview  
The toolchain acts as the entry point for common development workflows. It coordinates user commands and delegates their execution to specialized command handlers.  Its main responsibilities include: 
 - **Command-line interface** — Parse arguments and dispatch commands.
 - **Build management** — Coordinate compilation workflows.
 - **Project validation** — Check source code and project configuration.
 - **Auditing** — Provide project or compilation audit functionality.
 - **Package management** — Handle package-related operations.
 - **Workspace management** — Handle workspace-level operations.
 - **Compiler integration** — Interface with the Tolza compiler.
## Features  
The source tree defines the following command modules: 
 - **`build`** — Handles build operations.
 - **`check`** — Provides checking and validation operations.
 - **`audit`** — Handles auditing operations.
 - **`compiler`** — Provides compiler-related commands.
 - **`package`** — Handles package operations.
 - **`workspace`** — Handles workspace-related operations.  The exact behavior, available options, and maturity of each command depend on its implementation.
## Source Structure
```text
toolchain/ 
└── src/
    ├── cli_wrapper.cpp
    ├── cli_wrapper.hpp
    ├── command_audit.cpp
    ├── command_audit.hpp
    ├── command_build.cpp
    ├── command_build.hpp
    ├── command_check.cpp
    ├── command_check.hpp
    ├── command_compiler.cpp
    ├── command_compiler.hpp
    ├── command_package.cpp
    ├── command_package.hpp
    ├── command_workspace.cpp
    ├── command_workspace.hpp
    └── toolchain/
        ├── main.cpp
        ├── parser_command.cpp
        ├── parser_command.hpp
        ├── toolchain.cpp
        └── toolchain.hpp 
```
## Core Components 
 - **`cli_wrapper.cpp` / `cli_wrapper.hpp`** — Command-line interaction wrapper.
 - **`command_build.cpp` / `command_build.hpp`** — Build command implementation.
 - **`command_check.cpp` / `command_check.hpp`** — Check command implementation.
 - **`command_audit.cpp` / `command_audit.hpp`** — Audit command implementation.
 - **`command_compiler.cpp` / `command_compiler.hpp`** — Compiler command implementation.
 - **`command_package.cpp` / `command_package.hpp`** — Package command implementation.
 - **`command_workspace.cpp` / `command_workspace.hpp`** — Workspace command implementation.
 - **`toolchain/main.cpp`** — Toolchain executable entry point.
 - **`toolchain/parser_command.cpp` / `toolchain/parser_command.hpp`** — Command-line parsing.
 - **`toolchain/toolchain.cpp` / `toolchain/toolchain.hpp`** — Core toolchain logic.  The `.hpp` files provide declarations and interfaces, while the `.cpp` files contain their corresponding implementations.
## Architecture  
The toolchain is organized around three main layers:  
1. **Entry point and command parsing** — Initialize the executable and interpret command-line arguments. 
2. **Command dispatch and execution** — Route commands to their dedicated handlers. 
3. **Core operations** — Coordinate compiler integration and project-level workflows.  This separation keeps command-specific behavior independent from the central command-line infrastructure and makes individual commands easier to maintain and extend.
## Design Goals  
The toolchain aims to provide: 
 - **A unified CLI** for common development workflows.
 - **Modular commands** with dedicated implementations.
 - **Clear separation of concerns** between parsing, dispatch, and execution.
 - **Compiler integration** through a consistent command interface.
 - **Extensibility** as Tolza's build system and project management capabilities evolve.  

Tolza's toolchain is under active development. Its command syntax, behavior, and supported workflows may change as the project matures.

# Profile

Profiles are located at `profile/` folder.

Profiles are collections of compilation options.

The project's base configuration is `your_project/tolza.toml`. It defines the default compilation options and the project's configuration. Profiles located in `profile/` override or extend these defaults.

Define build profile composition in the root `profile` field of `your_project/tolza.toml`. Profiles names must correspond to files in the `profile/` folder.

> It's possible to define a composition of profiles: `profile = "linux|posix|release"`

The composition affects the build file name and executable file name :

e.g. `profile = "windows"` -> `my_app-windows`, `profile = "linux|arm"` -> `my_app-linux-arm`

> The composition order affects the final configuration. Profiles are applied from left to right. When multiple profiles override the same option, the value from the last applied profile takes precedence.

> For fine-grained profile composition, profiles can define options that are disabled by default. Uncommenting or enabling these options allows them to participate in the composition. Merge modes can also be specified for selected option sets.

## Profile composition

```mermaid
flowchart TD
  AA[my_app] --> A[tolza.toml]
  subgraph PROFILES["/profile"]
    C[debug.toml]
    C3[linux.toml]
    C2[windows.toml]
    C1[release.toml]
  end
  A --> PROFILES

  A -. base options .-> D["profile = 'linux|release'"]
  D -. merge .-> C3
  C3 -. merge .-> C1
  C1 -. merge .-> C5[CLI profiles specified]
  C5 -. merge .-> C4[CLI other options]
  C4 .->|--profiles '...'| C5

  C4 .-> E[Final compilation options]
  E -. compilation .-> G["/build/linux-release/my_app-linux-release.x86_64"]
```