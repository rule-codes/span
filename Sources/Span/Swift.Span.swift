#if !hasFeature(Embedded)
    extension Swift::Span where Element: ~Copyable {

        @unsafe
        @inlinable
        public func withUnsafeBufferPointer<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (UnsafeBufferPointer<Element>) async throws(Failure) -> Result
        ) async throws(Failure) -> Result {
            let buffer = withUnsafeBufferPointer { buffer in unsafe buffer }
            return try await unsafe body(buffer)
        }
    }
#endif
