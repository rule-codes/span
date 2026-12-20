import Span
import Testing

extension `Span Tests` {
    @Suite struct `Span pointers stay valid across a suspension` {

        actor Kernel {

            func count(_ buffer: UnsafeBufferPointer<UInt8>) -> Int {
                buffer.count
            }

            func fill(
                _ buffer: UnsafeMutableBufferPointer<UInt8>,
                from start: Int,
                count: Int
            ) -> Int {
                for offset in 0..<count {
                    unsafe buffer.initializeElement(at: start + offset, to: UInt8(offset + 1))
                }
                return count
            }
        }

        struct Rejected: Swift.Error {}

        @Test(.timeLimit(.minutes(1)))
        func `a span lends its elements to a body that suspends`() async {
            let kernel = Kernel()
            let storage: [UInt8] = [1, 2, 3, 4]
            let count = await unsafe storage.span.withUnsafeBufferPointer { buffer async in
                // SAFETY: the pointer is valid for the whole body, which the span lends it for and which awaits the actor before it returns.
                nonisolated(unsafe) let buffer = unsafe buffer
                return unsafe await kernel.count(buffer)
            }
            #expect(count == 4)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a raw span lends its bytes to a body that suspends`() async {
            let kernel = Kernel()
            let storage: [UInt8] = [1, 2, 3]
            let count = await unsafe storage.span.bytes.withUnsafeBytes { buffer async in
                // SAFETY: the pointer is valid for the whole body, which the span lends it for and which awaits the actor before it returns.
                nonisolated(unsafe) let buffer = unsafe buffer.assumingMemoryBound(to: UInt8.self)
                return unsafe await kernel.count(buffer)
            }
            #expect(count == 3)
        }

        @Test(.timeLimit(.minutes(1)))
        func `an output span keeps the count its suspending body sets`() async {
            let kernel = Kernel()
            let buffer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 8)
            defer { unsafe buffer.deallocate() }
            var output = unsafe Span<UInt8>.Output(buffer: buffer, initializedCount: 0)
            output.append(9)
            await unsafe output.withUnsafeMutableBufferPointer { buffer, initializedCount async in
                // SAFETY: the pointer is valid for the whole body, which the span lends it for and which awaits the actor before it returns.
                nonisolated(unsafe) let buffer = unsafe buffer
                initializedCount += unsafe await kernel.fill(buffer, from: initializedCount, count: 3)
            }
            #expect(output.count == 4)
            #expect(output.span[0] == 9)
            #expect(output.span[3] == 3)
        }

        @Test(.timeLimit(.minutes(1)))
        func `an output span keeps the count when its body throws`() async {
            let kernel = Kernel()
            let buffer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 8)
            defer { unsafe buffer.deallocate() }
            var output = unsafe Span<UInt8>.Output(buffer: buffer, initializedCount: 0)
            do throws(Rejected) {
                try await unsafe output.withUnsafeMutableBufferPointer {
                    buffer,
                    initializedCount async throws(Rejected) in
                    // SAFETY: the pointer is valid for the whole body, which the span lends it for and which awaits the actor before it returns.
                    nonisolated(unsafe) let buffer = unsafe buffer
                    initializedCount += unsafe await kernel.fill(buffer, from: 0, count: 2)
                    throw Rejected()
                }
                Issue.record("the body's error did not reach the caller")
            } catch {
                #expect(output.count == 2)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an output raw span keeps the count its suspending body sets`() async {
            let kernel = Kernel()
            let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 8, alignment: 1)
            defer { unsafe buffer.deallocate() }
            var output = unsafe Span<UInt8>.Raw.Output(buffer: buffer, initializedCount: 0)
            await unsafe output.withUnsafeMutableBytes { buffer, initializedCount async in
                // SAFETY: the pointer is valid for the whole body, which the span lends it for and which awaits the actor before it returns.
                nonisolated(unsafe) let buffer = unsafe buffer.assumingMemoryBound(to: UInt8.self)
                initializedCount += unsafe await kernel.fill(buffer, from: 0, count: 5)
            }
            #expect(output.byteCount == 5)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a synchronous body inside an async function stays synchronous`() async {
            let storage: [UInt8] = [1, 2]
            let count = storage.span.withUnsafeBufferPointer { buffer in buffer.count }
            #expect(count == 2)
        }
    }
}
