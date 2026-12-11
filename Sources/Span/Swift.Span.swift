#if !hasFeature(Embedded)
    extension Swift::Span where Element: ~Copyable {

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the body is async and a `Span` cannot cross a suspension point; no safe form exists.
        public func withUnsafeBufferPointer<Result: ~Copyable, Failure: Swift::Error>(
            _ body: (UnsafeBufferPointer<Element>) async throws(Failure) -> Result
        ) async throws(Failure) -> Result {
            let buffer = withUnsafeBufferPointer { buffer in unsafe buffer }
            return try await unsafe body(buffer)
        }
    }
#endif
