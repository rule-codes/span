public import Index
public import Ordinal

extension Span.`Protocol` where Self: ~Copyable, Self: ~Escapable {

    public typealias Mutable = __SpanMutableProtocol
}

public protocol __SpanMutableProtocol: Span.`Protocol`, ~Copyable {

    var mutableSpan: Swift::MutableSpan<Element> { @_lifetime(&self) mutating get }

    @_lifetime(&self)
    mutating func mutableSpan(count: Index<Element>.Count) -> Swift::MutableSpan<Element>
}
