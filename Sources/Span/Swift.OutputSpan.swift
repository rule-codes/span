#if !hasFeature(Embedded)
    extension Swift::OutputSpan where Element: ~Copyable {

        @unsafe
        @inlinable
        public mutating func withUnsafeMutableBufferPointer<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (
                UnsafeMutableBufferPointer<Element>,
                _ initializedCount: inout Int
            ) async throws(Failure) -> Result
        ) async throws(Failure) -> Result {
            var (buffer, count) = unsafe withUnsafeMutableBufferPointer { buffer, initializedCount in
                unsafe (buffer, initializedCount)
            }
            defer {
                let final = count
                unsafe withUnsafeMutableBufferPointer { _, initializedCount in
                    initializedCount = final
                }
            }
            return try await unsafe body(buffer, &count)
        }
    }
#endif
