import Stream

typealias CodableMessage = EncodableMessage & DecodableMessage

public protocol EncodableMessage: AnyObject {
    var contentType: ContentType? { get set }
    var contentLength: Int? { get set }
    var body: Body { get set }
}

public protocol DecodableMessage: AnyObject {
    var contentType: ContentType? { get }
    var contentEncoding: [ContentEncoding]? { get }
    var transferEncoding: [TransferEncoding]? { get }
    var contentLength: Int? { get set }
    var body: Body { get set }
}

extension Request: CodableMessage {}
extension Response: CodableMessage {}

extension DecodableMessage {
    // TODO: Add support for Unicode.Encoding.Type
    public func readBody(as encoding: UTF8.Type) async throws -> String {
        .init(decoding: try await readBody(), as: encoding)
    }

    public func readBody() async throws -> [UInt8] {
        switch body {
        // TODO: Do we need caching?
        case .input(let stream):
            let bytes = try await readBody(from: stream)
            self.body = .input(MemoryStream(bytes))
            return bytes
        // NOTE: for Tests
        case .output(let writer):
            let output = MemoryStream()
            try await writer(output)
            let bytes = output.withUnsafeBufferPointer([UInt8].init)
            return bytes
        }
    }

    private func readBody(from stream: StreamReader) async throws -> [UInt8] {
        do {
            let bytes: [UInt8]
            if let contentLength = self.contentLength {
                guard contentLength > 0 else {
                    return []
                }
                bytes = try await stream.read(count: contentLength) { bytes in
                    return [UInt8](bytes)
                }
            } else if self.transferEncoding?.contains(.chunked) == true {
                let reader = ChunkedStreamReader(baseStream: stream)
                bytes = try await reader.readUntilEnd()
            } else {
                throw Error.invalidRequest
            }
            return bytes
        } catch let error as StreamError where error == .insufficientData {
            throw Error.unexpectedEnd
        }
    }
}
