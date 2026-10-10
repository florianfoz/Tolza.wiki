# Compiler Architecture

The Tolza compiler is primarily written in C++. Its architecture is organized into specialized modules, using pooled storage, strongly typed identifiers, and dedicated mapping tables to manage compilation entities and semantic information.

# Architectural Principles

**Pool-based storage and identifier-driven references**

Compilation entities such as AST nodes, types, tokens, modules, and compilation units are managed through dedicated storage structures and identifiers. This reduces reliance on direct object ownership between subsystems and provides a consistent way to reference compiler entities.

**Centralized semantic mappings**

Dedicated mapping structures associate nodes with definitions, inferred types, resolved information, external declarations, and metadata. This keeps semantic information separate from the AST representation.

**Separation of compilation stages**

Lexing, parsing, semantic resolution, type handling, and code generation are organized into separate modules. The pipeline coordinates these components throughout compilation.

**Modular code generation**

The code generation subsystem separates general code generation from type handling, evaluation, debug information, and LLVM-related interfaces.

Keeping this information in dedicated tables separates semantic metadata from the underlying representation of the program.

# Compilation Pipeline

The compiler's front end processes Tolza source code and progressively builds the information required for semantic analysis and code generation.

The intended high-level flow is:

1. **Parsing** — Build the internal representation of the source code.
2. **Symbol and definition resolution** — Resolve references to declarations and definitions.
3. **Type analysis** — Infer and validate types where required by the language.
4. **Semantic analysis** — Validate program constructs and establish semantic relationships.
5. **Code generation** — Translate the analyzed program into LLVM IR.

The exact responsibilities and implementation status of individual stages may evolve as the compiler develops.


# Compiler Source Structure

## Directory Overview

```text
compiler/src/
├── ast/        # Abstract syntax tree and node storage
├── codegen/    # Code generation, evaluation, and type lowering
├── compiler/   # Compiler entry point and compilation units
├── ffi/        # C and JSON interface readers
├── id/         # Identifier types and ID utilities
├── lexer/      # Lexical analysis and token management
├── metacode/   # Preprocessing and token generation
├── misc/       # Diagnostics and notifications
├── module/     # Module representation and management
├── nexus/      # Shared forward declarations and integration
├── parser/     # Syntax analysis and AST construction
├── pipeline/   # Compilation stages and orchestration
├── pool/       # Entity storage and semantic mapping tables
├── resolver/   # Symbol resolution, inference, and evaluation
├── scope/      # Scope representation and storage
└── type/       # Type representation, pooling, and rules
```

## Core Components

- **`ast/`** — Defines AST nodes for declarations, expressions, literals, operations, and statements. Includes node pools and AST inspection utilities.
- **`lexer/`** — Converts source text into tokens and manages token storage.
- **`parser/`** — Implements parsing for declarations, expressions, statements, operations, and types, including error recovery.
- **`id/`** — Defines identifiers for compilation units, nodes, definitions, modules, scopes, tokens, and types.
- **`pool/`** — Provides stable storage and mapping structures connecting nodes to resolved data, definitions, external declarations, inferred types, and metadata.
- **`type/`** — Manages type representations, type storage, and type-related rules.
- **`scope/`** — Implements scope representation and scope storage.
- **`resolver/`** — Handles symbol resolution, semantic analysis, type inference, and evaluation-related analysis.
- **`module/`** — Provides module representation, storage, and associated utilities.
- **`metacode/`** — Implements preprocessing, metacode data management, and token generation.
- **`ffi/`** — Reads external interface descriptions from C headers and JSON.
- **`codegen/`** — Contains code generation infrastructure, evaluation utilities, type handling, debug information, and LLVM integration.
- **`pipeline/`** — Coordinates compilation stages, including preparation, configuration, resolution, module resolution, code generation, and linking.
- **`compiler/`** — Provides the main entry point, compilation-unit management, file information, I/O, and command-line parsing.
- **`misc/`** — Contains diagnostic output and notification utilities.
- **`nexus/`** — Contains shared declarations used to connect compiler components.

---

Tolza's compiler remains under active development, and its internal architecture may change as the language specification and implementation mature.