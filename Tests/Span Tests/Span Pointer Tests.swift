import Span
import Testing

extension `Span Tests` {
    @Suite struct `Span pointers stay valid across a suspension` {

        actor Kernel {

            func bytes(_ count: Int) -> [UInt8] {
                (0..<count).map { UInt8($0 + 1) }
            }
        }

        struct Rejected: Swift.Error {}

        @Test(.timeLimit(.minutes(1)))
        func `a span lends its elements to a body that suspends`() async {
            let kernel = Kernel()
            let storage: [UInt8] = [1, 2, 3, 4]
            let count = await unsafe storage.span.withUnsafeBufferPointer { buffer async in
                let expected = await kernel.bytes(4)
                return unsafe buffer.elementsEqual(expected) ? buffer.count : 0
            }
            #expect(count == 4)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a raw span lends its bytes to a body that suspends`() async {
            let kernel = Kernel()
            let storage: [UInt8] = [1, 2, 3]
            let count = await unsafe storage.span.bytes.withUnsafeBytes { buffer async in
                let expected = await kernel.bytes(3)
                return unsafe buffer.elementsEqual(expected) ? buffer.count : 0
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
                for byte in await kernel.bytes(3) {
                    unsafe buffer.initializeElement(at: initializedCount, to: byte)
                    initializedCount += 1
                }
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
                    for byte in await kernel.bytes(2) {
                        unsafe buffer.initializeElement(at: initializedCount, to: byte)
                        initializedCount += 1
                    }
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
                for byte in await kernel.bytes(5) {
                    unsafe buffer.storeBytes(of: byte, toByteOffset: initializedCount, as: UInt8.self)
                    initializedCount += 1
                }
            }
            #expect(output.byteCount == 5)
        }

        @Test(.timeLimit(.minutes(1)))
        func `an output span takes a count up to its capacity and stops the process past it`() async {
            let buffer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 2)
            defer { unsafe buffer.deallocate() }
            var output = unsafe Span<UInt8>.Output(buffer: buffer, initializedCount: 0)
            await unsafe output.withUnsafeMutableBufferPointer { buffer, initializedCount async in
                unsafe buffer.initialize(repeating: 7)
                initializedCount = 2
            }
            #expect(output.count == 2)

            await #expect(processExitsWith: .failure) {
                let buffer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 2)
                var output = unsafe Span<UInt8>.Output(buffer: buffer, initializedCount: 0)
                await unsafe output.withUnsafeMutableBufferPointer { _, initializedCount async in initializedCount = 3 }
            }
            await #expect(processExitsWith: .failure) {
                let buffer = UnsafeMutableBufferPointer<UInt8>.allocate(capacity: 2)
                var output = unsafe Span<UInt8>.Output(buffer: buffer, initializedCount: 0)
                await unsafe output.withUnsafeMutableBufferPointer { _, initializedCount async in initializedCount = -1 }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an output raw span takes a count up to its capacity and stops the process past it`() async {
            let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 2, alignment: 1)
            defer { unsafe buffer.deallocate() }
            var output = unsafe Span<UInt8>.Raw.Output(buffer: buffer, initializedCount: 0)
            await unsafe output.withUnsafeMutableBytes { buffer, initializedCount async in
                unsafe buffer.initializeMemory(as: UInt8.self, repeating: 7)
                initializedCount = 2
            }
            #expect(output.byteCount == 2)

            await #expect(processExitsWith: .failure) {
                let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 2, alignment: 1)
                var output = unsafe Span<UInt8>.Raw.Output(buffer: buffer, initializedCount: 0)
                await unsafe output.withUnsafeMutableBytes { _, initializedCount async in initializedCount = 3 }
            }
            await #expect(processExitsWith: .failure) {
                let buffer = UnsafeMutableRawBufferPointer.allocate(byteCount: 2, alignment: 1)
                var output = unsafe Span<UInt8>.Raw.Output(buffer: buffer, initializedCount: 0)
                await unsafe output.withUnsafeMutableBytes { _, initializedCount async in initializedCount = -1 }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `a synchronous body inside an async function stays synchronous`() async {
            let storage: [UInt8] = [1, 2]
            let count = storage.span.withUnsafeBufferPointer { buffer in buffer.count }
            #expect(count == 2)
        }
    }
}
