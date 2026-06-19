import Stream

class ChunkedStreamReader: StreamReader {
    let baseStream: BufferedInputStream<ChunkedInputStream>

    init(baseStream: StreamReader, capacity: Int = 16384) {
        self.baseStream = BufferedInputStream(
            baseStream: ChunkedInputStream(baseStream: baseStream),
            capacity: capacity)
    }

    var buffered: Int {
        return baseStream.buffered
    }

    func cache(count: Int) async throws -> Bool {
        return try await baseStream.cache(count: count)
    }

    func peek() async throws -> UInt8 {
        return try await baseStream.peek()
    }

    func peek<T>(
        count: Int, body: (UnsafeRawBufferPointer) throws -> T
    ) async throws -> T {
        return try await baseStream.peek(count: count, body: body)
    }

    func read(_ type: UInt8.Type) async throws -> UInt8 {
        return try await baseStream.read(UInt8.self)
    }

    func read<T: FixedWidthInteger>(_ type: T.Type) async throws -> T {
        return try await baseStream.read(type)
    }

    func read<T>(
        count: Int,
        body: (UnsafeRawBufferPointer) throws -> T
    ) async throws -> T {
        return try await baseStream.read(count: count, body: body)
    }

    func read<T>(
        mode: PredicateMode,
        while predicate: (UInt8) -> Bool,
        body: (UnsafeRawBufferPointer) throws -> T
    ) async throws -> T {
        return try await baseStream.read(
            mode: mode,
            while: predicate,
            body: body)
    }

    func consume(count: Int) async throws {
        try await baseStream.consume(count: count)
    }

    func consume(_ byte: UInt8) async throws -> Bool {
        return try await baseStream.consume(byte)
    }

    func consume(
        mode: PredicateMode,
        while predicate: (UInt8) -> Bool
    ) async throws {
        return try await baseStream.consume(mode: mode, while: predicate)
    }
}
