#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Span
    import Testing

    extension Allocations {
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let spanArray: [Swift.Int] = [1, 2, 3]

        @Test
        func `Swift::Span.span makes no allocation`() {
            Self.record("Swift::Span.span", expected: 0) {
                let span = Self.spanArray.span
                Benchmark.consume(span.span.count)
            }
        }
    }
#endif
