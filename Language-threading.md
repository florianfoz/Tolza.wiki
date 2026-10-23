Multithreading is natively supported by the language.

The concurrency model is built around four concepts:

- **Pure computations:** asynchronous functions cannot access or modify external mutable state.
- **Asynchronous invocation:** the `async` prefix launches a function call in a separate execution thread.
- **Futures:** the result of an asynchronous call is automatically wrapped in `Future<T>`.
- **Message passing:** the `send` instruction allows an asynchronous computation to emit intermediate values before returning its final result.

The runtime automatically manages the message queue associated with each asynchronous execution.

# 1. Asynchronous Functions

An asynchronous computation uses a regular function, rule, or extension. No dedicated thread-function declaration is required.

An asynchronous function must satisfy the following constraints:

- All external values must be passed explicitly as parameters.
- Only global constants may be accessed implicitly.
- External mutable state cannot be accessed or modified.
- Intermediate values may be emitted using `send` if a message type is declared.

The function's return type remains `T`. When invoked asynchronously, its result is automatically wrapped in `Future<T>`.

**EBNF**
```ebnf
async_fn          = "async", (function | rule | extension),
                    [message], "{",
                    async_instructions, "}" ;

message           = "=>", type ;

async_instructions = { instruction | send_instruction } ;

send_instruction  = "send", expression ;
```

The optional message declaration specifies the type of intermediate values emitted by the computation.

**e.g.**
```rust
fn calculate(val a: i32, val b: i32) -> i32
    => str
{
    let c = a / b - a * b
    send "${c}"

    let d = c * b
    send "${d}"

    return d
}
```

In this example:

- The function returns an `i32`.
- The message type is `str`.
- Each `send` emits a string message.
- The final return value is distinct from the emitted messages.

The function can be called synchronously or asynchronously.

## 2. Asynchronous Invocation

The `async` keyword launches a function call asynchronously.

An asynchronous invocation always returns a `Future<T>`, where `T` is the function's declared return type.

### Syntax

```ebnf
async_call = "async", call ;
```

### Example

```rust
let future = async my_fn()

println("Continue execution")

val result = await future

println("Execution ended: ${result}")
```

The execution proceeds as follows:

1. `async my_fn()` launches the computation and returns a `Future<T>`.
2. The calling thread continues executing subsequent instructions.
3. `await future` waits until the asynchronous computation completes.
4. The resolved value is assigned to `result`.

The `async` prefix does not implicitly wait for the computation to finish.

## 3. Awaiting a Future

The `await` keyword waits for the completion of an asynchronous computation and retrieves its final result.

### Syntax

```ebnf
await_val = "await", variable ;
```

### Semantics

- `await` accepts a future of type `Future<T>`.
- It waits until the future is resolved.
- It evaluates to the future's target type `T`.
- The current thread is blocked until the result becomes available.
- Once the future is resolved, execution continues with the next instruction.

For example, awaiting a `Future<i32>` produces an `i32`.

```rust
let future = async calculate(10, 2)

val result = await future
// result has type i32
```

The asynchronous computation continues independently while the calling thread waits.

## 4. Asynchronous Invocation with Messages

An asynchronous computation may emit intermediate values through a FIFO message queue.

Messages are delivered in the order in which they are emitted. The runtime manages the queue and associates it with the corresponding asynchronous execution.

Messages are intended primarily for asynchronous communication, but the mechanism may also be useful for debugging or stepping through computations.

### Syntax

```ebnf
async_msg = "async", call, "=>", binding,
            "{", instructions, "}" ;
```

The `=>` operator introduces a message handler.

The binding declares the variable used to access each received message.

### Example

```rust
val future = async calculate(args...) => ref out {
    // Executed for each received message
    println(out)
}

println("Continue execution")

val result = await future
// The final result is available here.
```

In this example:

1. The asynchronous computation starts.
2. Each emitted message is delivered to the message handler.
3. The calling thread may continue executing subsequent instructions.
4. `await future` waits for completion and retrieves the final result.

The message handler processes intermediate messages; it does not replace the future's final result.

### Message Type

When a function declares a message type using `=> type`, every value emitted with `send` must conform to that type.

For example:

```rust
fn process() -> i32 => str {
    send "Processing"
    send "Completed"
    return 42
}
```

The function returns an `i32` and emits messages of type `str`.

## 5. Runtime Guarantees

The native concurrency model provides the following guarantees:

- **Asynchronous execution:** `async` launches a computation independently of the calling thread.
- **Typed results:** asynchronous calls return `Future<T>`.
- **Explicit synchronization:** `await` waits for completion and retrieves the final value.
- **Ordered messages:** messages are delivered through a FIFO queue.
- **Automatic queue management:** the runtime manages the message queue associated with each asynchronous execution.
- **Controlled data access:** asynchronous computations cannot access or modify external mutable state.
- **Function reuse:** regular functions, rules, and extensions can be invoked asynchronously without requiring dedicated thread-function declarations.

## 6. Design Principles

The concurrency model follows three main principles:

1. **Simplicity:** `async` launches work, `await` retrieves its result, and `send` emits intermediate messages.
2. **Predictability:** typed futures and ordered message delivery make asynchronous execution easier to reason about.
3. **Explicit communication:** inputs are passed through parameters, the final result is returned through a future, and intermediate values are transmitted through messages.

Together, these mechanisms provide native multithreading without requiring a separate programming model for asynchronous functions.
