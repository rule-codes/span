extension __Span {

    public protocol `Protocol`: ~Copyable, ~Escapable {

        associatedtype Element: ~Copyable

        var span: Swift::Span<Element> { @_lifetime(borrow self) get }
    }
}

extension __Span.`Protocol` where Self: ~Copyable, Self: ~Escapable {

    public typealias Mutable = __Span.Mutable.`Protocol`
}
