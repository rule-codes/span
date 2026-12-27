#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Span
    import Testing

    extension Allocations {
        static let asyncArray: [Swift.Int] = [1, 2, 3]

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
            let storage = UnsafeMutableBufferPointer<Swift.Int>.allocate(capacity: 3)
            defer { unsafe storage.deallocate() }
            Self.record("Swift::OutputSpan.withUnsafeMutableBufferPointer(_:)", expected: 0) { () async in
                var output = unsafe OutputSpan(buffer: storage, initializedCount: 0)
                await unsafe output.withUnsafeMutableBufferPointer { buffer, initializedCount async in
                    unsafe buffer.initialize(repeating: 7)
                    initializedCount = buffer.count
                }
                Benchmark.consume(output.count)
                _ = unsafe output.finalize(for: storage)
            }
        }

        @Test
        func `Swift::OutputRawSpan.withUnsafeMutableBytes(_:) async makes no allocation`() {
            let storage = UnsafeMutableRawBufferPointer.allocate(byteCount: 3, alignment: 1)
            defer { unsafe storage.deallocate() }
            Self.record("Swift::OutputRawSpan.withUnsafeMutableBytes(_:)", expected: 0) { () async in
                var output = unsafe OutputRawSpan(buffer: storage, initializedCount: 0)
                await unsafe output.withUnsafeMutableBytes { buffer, initializedCount async in
                    unsafe buffer.initializeMemory(as: Swift.UInt8.self, repeating: 7)
                    initializedCount = buffer.count
                }
                Benchmark.consume(output.byteCount)
                _ = unsafe output.finalize(for: storage)
            }
        }
    }
#endif
