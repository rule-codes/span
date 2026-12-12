#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Span
    import Testing

    extension Allocations {
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let asyncArray: [Swift.Int] = [1, 2, 3]
        // SAFETY: allocated once at first use; each counted body writes it from the start.
        nonisolated(unsafe) static let outputBuffer = UnsafeMutableBufferPointer<Swift.Int>.allocate(capacity: 3)
        // SAFETY: allocated once at first use; each counted body writes it from the start.
        nonisolated(unsafe) static let outputBytes = UnsafeMutableRawBufferPointer.allocate(byteCount: 3, alignment: 1)

        @Test
        func `Swift::Span.withUnsafeBufferPointer(_:) async makes no allocation`() {
            Self.record("Swift::Span.withUnsafeBufferPointer(_:)", expected: 0) { () async in
                let span = Self.asyncArray.span
                let count = await unsafe span.withUnsafeBufferPointer { buffer async in buffer.count }
                Benchmark.consume(count)
            }
        }

        @Test
        func `Swift::RawSpan.withUnsafeBytes(_:) async makes no allocation`() {
            Self.record("Swift::RawSpan.withUnsafeBytes(_:)", expected: 0) { () async in
                let bytes = Self.asyncArray.span.bytes
                let count = await unsafe bytes.withUnsafeBytes { buffer async in buffer.count }
                Benchmark.consume(count)
            }
        }

        @Test
        func `Swift::OutputSpan.withUnsafeMutableBufferPointer(_:) async makes no allocation`() {
            Self.record("Swift::OutputSpan.withUnsafeMutableBufferPointer(_:)", expected: 0) { () async in
                var output = unsafe OutputSpan(buffer: Self.outputBuffer, initializedCount: 0)
                await unsafe output.withUnsafeMutableBufferPointer { buffer, initializedCount async in
                    unsafe buffer.initialize(repeating: 7)
                    initializedCount = buffer.count
                }
                Benchmark.consume(output.count)
                _ = unsafe output.finalize(for: Self.outputBuffer)
            }
        }

        @Test
        func `Swift::OutputRawSpan.withUnsafeMutableBytes(_:) async makes no allocation`() {
            Self.record("Swift::OutputRawSpan.withUnsafeMutableBytes(_:)", expected: 0) { () async in
                var output = unsafe OutputRawSpan(buffer: Self.outputBytes, initializedCount: 0)
                await unsafe output.withUnsafeMutableBytes { buffer, initializedCount async in
                    unsafe buffer.initializeMemory(as: Swift.UInt8.self, repeating: 7)
                    initializedCount = buffer.count
                }
                Benchmark.consume(output.byteCount)
                _ = unsafe output.finalize(for: Self.outputBytes)
            }
        }
    }
#endif
