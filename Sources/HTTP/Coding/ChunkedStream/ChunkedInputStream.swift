import Stream

class ChunkedInputStream: InputStream {
    let baseStream: StreamReader

    init(baseStream: StreamReader) {
        self.baseStream = baseStream
    }

    var isEmpty = false
    var remainingChunkBytes = 0

    func read(
        to pointer: UnsafeMutableRawPointer,
        byteCount requested: Int
    ) async throws -> Int {
        guard !isEmpty else {
            return 0
        }

        if remainingChunkBytes == 0 {
            remainingChunkBytes =
                try await baseStream.read(until: .cr) { bytes -> Int in
                    guard let size = Int(from: bytes, radix: 16) else {
                        throw Error.invalidRequest
                    }
                    return size
                }
            try await readLineEnd()
        }

        guard remainingChunkBytes > 0 else {
            try await readLineEnd()
            isEmpty = true
            return 0
        }

        let count = min(remainingChunkBytes, requested)
        try await baseStream.read(count: count) { bytes in
            pointer.copyMemory(from: bytes.baseAddress!, byteCount: bytes.count)
        }
        remainingChunkBytes -= count
        if remainingChunkBytes == 0 {
            try await readLineEnd()
        }
        return count
    }

    @inline(__always)
    func readLineEnd() async throws {
        guard try await baseStream.consume(.cr),
              try await baseStream.consume(.lf) else
        {
            throw Error.invalidRequest
        }
    }
}
