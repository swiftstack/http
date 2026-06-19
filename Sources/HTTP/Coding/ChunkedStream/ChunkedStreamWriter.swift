import Stream

class ChunkedStreamWriter: StreamWriter {
    let baseStream: StreamWriter

    init(baseStream: StreamWriter) {
        self.baseStream = baseStream
    }

    func write(_ bytes: UnsafeRawPointer, byteCount: Int) async throws {
        try await baseStream.write(String(byteCount, radix: 16))
        try await baseStream.write(Constants.lineEnd)
        try await baseStream.write(bytes, byteCount: byteCount)
        try await baseStream.write(Constants.lineEnd)
    }

    func write(_ byte: UInt8) async throws {
        var copy = byte
        try await write(&copy, byteCount: 1)
    }

    func write<T: FixedWidthInteger>(_ value: T) async throws {
        var copy = value.bigEndian
        try await write(&copy, byteCount: MemoryLayout<T>.size)
    }

    func flush() async throws {
        try await baseStream.flush()
    }

    func close() async throws {
        try await baseStream.write("0\r\n\r\n")
    }
}
