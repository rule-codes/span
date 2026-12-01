# span

Use this package when your type lends its contiguous storage as a `Swift.Span` and you want generic code to accept it alongside a plain span or an array. Conform to `Span.Protocol`, or to `Span.Protocol.Mutable` when the storage can also be written. The names `Span<Element>.Mutable`, `Span<Element>.Output`, `Span.Raw`, `Span.Raw.Mutable` and `Span.Raw.Output` come from swift-standard-library-extensions, which this package re-exports; they are the standard library's `MutableSpan`, `OutputSpan`, `RawSpan`, `MutableRawSpan` and `OutputRawSpan`. To hand a span's memory to something that uses it while your function is suspended, such as a kernel operation that completes later, use the asynchronous `withUnsafeBufferPointer`, `withUnsafeBytes`, `withUnsafeMutableBufferPointer` and `withUnsafeMutableBytes`. For an address and a length that outlive a borrow, use swift-memory.

## Laws

- `Swift.Span` conforms to `Span.Protocol` by vending itself, and `Swift.Array` conforms by vending its own span.
- The package declares no span type of its own. A name under `Span` is a typealias of a standard library span, so it borrows its memory and cannot outlive it.
- The mutable-span protocol has one path, `Span.Protocol.Mutable`.
- The asynchronous pointer methods keep the pointer valid until their body returns, across every suspension in it. The body must not return, by value, by throwing or on cancellation, while anything it gave the pointer to can still read or write the memory.
- On `Span.Output` and `Span.Raw.Output` the body receives the initialized count and must leave it equal to the number of elements, or bytes, that are initialized when it returns. The span takes that count also when the body throws.
- A synchronous body still selects the standard library's synchronous method, inside an `async` function too. A body written with an explicit signature selects the asynchronous method only when that signature says `async`.
- The asynchronous pointer methods follow the Swift Evolution pitch "Asynchronous access to pointers of spans" and go when the standard library has them.
- The `Byte` trait gates nothing.
- With the `Iterator` trait, a conformer that is also `Iterable` iterates its span in chunks. Each iterator borrows the storage on its own, so two iterators over one value advance independently.
