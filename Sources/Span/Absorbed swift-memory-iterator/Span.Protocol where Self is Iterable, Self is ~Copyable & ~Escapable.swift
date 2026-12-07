#if Iterator
    public import Iterator
    extension Span.`Protocol` where Self: Iterable, Self: ~Copyable & ~Escapable {

        @inlinable
        @_lifetime(borrow self)
        // swift-linter:disable:next compound identifier
        // REASON: the default witness of `Iterable.makeIterator()` (package iterator), the name `Swift.Sequence.makeIterator()` sets; the rule does not see the `where Self: Iterable` that makes it a witness.
        public borrowing func makeIterator() -> Iterator::Iterator.Chunk<Element> {
            Iterator::Iterator.Chunk(span)
        }
    }
#endif
