#if !hasFeature(Embedded)
    extension Swift::OutputRawSpan {

        @unsafe
        @inlinable
        public mutating func withUnsafeMutableBytes<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (
                UnsafeMutableRawBufferPointer,
                _ initializedCount: inout Int
            ) async throws(Failure) -> Result
        ) async throws(Failure) -> Result {
            var (buffer, count) = unsafe withUnsafeMutableBytes { buffer, initializedCount in
                unsafe (buffer, initializedCount)
            }
            defer {
                let final = count
                unsafe withUnsafeMutableBytes { _, initializedCount in
                    initializedCount = final
                }
            }
            return try await unsafe body(buffer, &count)
        }
    }
#endif
