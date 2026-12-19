#if !hasFeature(Embedded)
    extension Swift::RawSpan {

        @unsafe
        @inlinable
        public func withUnsafeBytes<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (UnsafeRawBufferPointer) async throws(Failure) -> Result
        ) async throws(Failure) -> Result {
            let buffer = withUnsafeBytes { buffer in unsafe buffer }
            return try await unsafe body(buffer)
        }
    }
#endif
