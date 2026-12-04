extension Swift::Span: Span.`Protocol` {

    @inlinable
    public var span: Swift::Span<Element> {
        @_lifetime(borrow self) get { self }
    }
}
