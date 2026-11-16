Tolza provides native multithreading and parallel execution through asynchronous function invocations.

Its concurrency model is built around four main concepts:

- **Asynchronous invocation:** the `async` prefix launches a function call in an independent execution thread.
- **Futures:** an asynchronous invocation returns a `Future<T>` containing the eventual result.
- **Synchronization:** `await` waits for a future to complete and retrieves its result.
- **Message passing:** the `send` instruction allows an asynchronous computation to emit intermediate values.

The runtime manages the message queue associated with each asynchronous execution.

# 1. Asynchronous Invocation

The `async` prefix can be applied to a regular function call to execute it independently of the calling thread.

An asynchronous invocation returns a `Future<T>`, where `T` is the function's declared return type.

Asynchronous functions follow these constraints:

- All external values must be passed explicitly as parameters.
- Only global constants may be accessed implicitly.
- External mutable state cannot be accessed or modified implicitly.

**EBNF**
```ebnf
async_call = "async", call ;
```

**e.g.**
```rust
fn calculate(val a: s32, val b: s32) -> s32 {
    return a * b
}

fn main() {
    let future = async calculate(10, 20)

    println("Continue execution")

    let result = await future

    println("Execution ended: ${result}")
}
```

The execution proceeds as follows:

1. `async calculate(10, 20)` launches the computation and returns a `Future<s32>`.
2. The calling thread continues executing subsequent instructions.
3. `await future` waits until the asynchronous computation completes.
4. The resolved value is returned.
5. The future is consumed and its associated resources are released.

The `async` prefix does not implicitly wait for the computation to finish.

## 1.1 Capability Lifetime

When a function is invoked asynchronously, the lifetime of its parameter capabilities is extended until the asynchronous execution completes.

These capabilities remain valid until one of the following events:

- The corresponding `Future` is explicitly awaited using `await`.
- The scope owning the asynchronous invocation is exited, in which case the runtime implicitly waits for the thread to complete.

This ensures that an asynchronous execution cannot access memory through expired capabilities.

# 2. Awaiting a Future

The `await` keyword waits for the completion of an asynchronous computation and retrieves its final result.

**EBNF**
```ebnf
await_expr = "await", variable ;
```

## Semantics

- `await` accepts a future of type `Future<T>`.
- It waits until the asynchronous computation completes.
- It evaluates to the future's target type `T`.
- The current thread waits until the result becomes available.
- Once resolved, execution continues with the next instruction.
- The future is consumed by the operation.
- Capabilities held by the asynchronous computation are released once execution has completed.

For example, awaiting a `Future<s32>` produces an `s32`.

```rust
let future = async calculate(10, 2)

let result = await future
// result has type s32
```

## 2.1 Error Handling

Errors are handled through the function's regular return type.

An asynchronous function returning `Result<T, E>` produces a `Future<Result<T, E>>`.

The `await` operation retrieves the `Result` when the computation terminates.

```rust
fn process() -> Result<s32, Error> {
    if something_wrong() {
        return Err(Error.InvalidData)
    }

    return Ok(42)
}

fn main() {
    let future = async process()

    let result = await future

    match result {
        Ok(value) => println(value),
        Err(error) => println(error)
    }
}
```

An error does not require a special asynchronous cancellation mechanism. The computation terminates normally by returning its error value.

# 3. Structured Execution and Scope Lifetime

Asynchronous executions are structured around the scope in which they are invoked.

An asynchronous task cannot outlive the scope that owns its invocation.

Every asynchronous invocation must therefore be completed before leaving its owning scope.

This can happen in two ways:

- Explicitly, by using `await`.
- Implicitly, when execution leaves the scope.

## 3.1 Implicit Await at Scope Exit

When leaving a scope, the runtime waits for all asynchronous executions launched within that scope that have not already been awaited.

```rust
fn main() {
    var data = create_array()

    {
        let future = async process(data)

        println("Working...")

    } // Implicitly waits for future.

    // All asynchronous executions from the scope
    // have completed.
}
```

The scope cannot finish while one of its asynchronous executions is still running.

## 3.2 Capability Lifetime

The implicit wait also guarantees that parameter capabilities held by asynchronous executions remain valid until those executions complete.

```rust
fn main() {
    var data = create_array()

    {
        let future = async process(data)

        // Capabilities remain valid while
        // the asynchronous execution is active.

    } // Waits for process to finish.

    // The capabilities are released.
}
```

This prevents an asynchronous execution from accessing memory after the corresponding scope has ended.

## 3.3 No Detached Threads

Tolza does not implicitly detach asynchronous executions.

A task must be completed before its owning scope exits. This prevents asynchronous executions from accidentally outliving the variables and capabilities they depend on.

There is no `cancel` operation in the concurrency model. Tasks terminate by completing their execution or by returning an error through their declared result type.

## 4. Asynchronous Invocation with Messages

An asynchronous computation may emit intermediate values through a FIFO message queue.

Messages are delivered in the order in which they are emitted. The runtime manages the queue and associates it with the corresponding asynchronous execution.

Messages are intended primarily for asynchronous communication, but the mechanism may also be useful for debugging or monitoring computations.

## 4.1 Message Declaration

A function can declare the type of messages it may emit using `=> type`.

```rust
fn calculate(val a: s32, val b: s32) -> s32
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

- The function returns an `s32`.
- The message type is `str`.
- Each `send` emits a string message.
- The final return value is distinct from the emitted messages.

The function can be called synchronously or asynchronously. The message mechanism is relevant to asynchronous execution.

## 4.2 Message Handler

An asynchronous invocation may define a handler for received messages.

```ebnf
async_msg = "async", call, "=>", binding,
            "{", instructions, "}" ;
```

The `=>` operator introduces a message handler.

The binding declares the variable used to access each received message.

```rust
fn calculate() -> s32 => str {
    send "Starting"
    send "Processing"
    send "Completed"

    return 42
}

fn main() {
    let future = async calculate() => ref message {
        println(message)
    }

    let result = await future
}
```

The execution proceeds as follows:

1. The asynchronous computation starts.
2. Each emitted message is placed in its associated FIFO queue.
3. The message handler processes received messages.
4. `await future` waits for completion and retrieves the final result.

The message handler processes intermediate messages; it does not replace the future's final result.

## 4.3 Message Type

When a function declares a message type using `=> type`, every value emitted with `send` must conform to that type.

For example:

```rust
fn process() -> s32 => str {
    send "Processing"
    send "Completed"

    return 42
}
```

The function returns an `s32` and emits messages of type `str`.

# 5. Runtime Guarantees

The concurrency model provides the following guarantees:

- **Asynchronous execution:** `async` launches a computation independently of the calling thread.
- **Typed results:** asynchronous calls return `Future<T>`.
- **Explicit synchronization:** `await` waits for completion and retrieves the final value.
- **Structured execution:** asynchronous tasks cannot outlive their owning scope.
- **Implicit synchronization:** leaving a scope waits for its remaining asynchronous executions.
- **Capability safety:** parameter capabilities remain valid for the duration of their asynchronous execution.
- **Ordered messages:** messages are delivered through a FIFO queue.
- **Automatic queue management:** the runtime manages the message queue associated with each asynchronous execution.
- **Controlled data access:** asynchronous computations cannot access or modify external mutable state implicitly.

# 6. Design Principles

The concurrency model follows four main principles:

1. **Simplicity:** `async` launches work, `await` retrieves its result, and `send` emits intermediate messages.
2. **Predictability:** typed futures, explicit parameter modes and structured execution make asynchronous behavior easier to reason about.
3. **Memory safety:** existing ownership and capability rules control access to data throughout asynchronous execution.
4. **Explicit communication:** inputs are passed through parameters, final results are returned through futures, and intermediate values are transmitted through messages.

Together, these mechanisms provide native multithreading and parallel execution while reusing Tolza's existing memory and capability model.