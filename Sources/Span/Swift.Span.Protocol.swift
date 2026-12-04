extension Swift::Span {

    public typealias `Protocol` = Span::__SpanProtocol
}

public protocol __SpanProtocol: ~Copyable, ~Escapable {

    associatedtype Element: ~Copyable

    var span: Swift::Span<Element> { @_lifetime(borrow self) get }
}
