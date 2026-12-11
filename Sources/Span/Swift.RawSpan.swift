#if !hasFeature(Embedded)
    extension Swift::RawSpan {

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the body is async and a `Span` cannot cross a suspension point; no safe form exists.
        public func withUnsafeBytes<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (UnsafeRawBufferPointer) async throws(Failure) -> Result
        ) async throws(Failure) -> Result {
            let buffer = withUnsafeBytes { buffer in unsafe buffer }
            return try await unsafe body(buffer)
        }
    }
#endif
