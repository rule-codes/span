#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Iterator
    import Span
    import Testing

    extension Allocations {
        fileprivate struct Values: Span::__Span.`Protocol`, Iterable {
            let values: [Swift.Int]

            typealias Iterator = Iterator::Iterator.Chunk<Swift.Int>

            var span: Swift::Span<Swift.Int> {
                @_lifetime(borrow self) borrowing get { values.span }
            }
        }

        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) fileprivate static let iterableValues = Values(values: [1, 2, 3])

        @Test
        func `Span.Protocol.makeIterator() makes no allocation`() {
            Self.record("Span.`Protocol`.makeIterator()", expected: 0) {
                var iterator = Self.iterableValues.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }
    }
#endif
