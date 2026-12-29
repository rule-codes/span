# span

Use this package when your type lends its contiguous storage as a Swift.Span and you want generic code to accept it alongside a plain span or an array.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/span", branch: "main")`
- `.product(name: "Span", package: "span")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Span` (library)

## Traits

- `Iterator`
- `Byte`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Span

- `Span` (typealias)
- `Span.Protocol` (typealias)
