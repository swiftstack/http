import Stream
import AsyncJSON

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

extension EncodableMessage {
    public func encode(
        _ string: String,
        as type: TextSubtype = .plain
    ) {
        body = .output(string)
        contentLength = string.utf8.count
        contentType = .init(mediaType: .text(type))
    }

    public func encode(
        _ object: Encodable,
        as type: ApplicationSubtype
    ) throws {
        switch type {
        case .json:
            // TODO: Use stream + chunked?
            let bytes = try JSON.encode(encodable: object)
            body = .output(bytes)
            contentLength = bytes.count
            contentType = .json

        case .formURLEncoded:
            let bytes = try FormURLEncoded.encode(encodable: object)
            body = .output(bytes)
            contentLength = bytes.count
            contentType = .formURLEncoded

        default:
            throw HTTP.Error.unsupportedContentType
        }
    }
}

extension DecodableMessage {
    public func decode<T: Decodable>(
        _ model: T.Type,
    ) async throws -> T {
        guard let contentType else {
            throw Error.invalidContentTypeHeader
        }
        return try await self.decode(model, as: contentType)
    }

    public func decode<T: Decodable>(
        _ type: T.Type,
        as contentType: ContentType
    ) async throws -> T {
        switch contentType.mediaType {
        case .application(let subtype): try await decode(type, as: subtype)
        default: throw Error.unsupportedMediaType
        }
    }

    public func decode<T: Decodable>(
        _ type: T.Type,
        as subtype: ApplicationSubtype
    ) async throws -> T {
        switch subtype {
        case .json:
            switch body {
            case .input(let reader):
                // TODO: benchmark sync json
                let json = try await JSON.Value.decode(from: reader)
                return try .init(from: JSON.Decoder(json))
            default:
                throw Error.unsupportedMediaType
            }
        case .formURLEncoded:
            // TODO: Use stream
            let bytes = try await readBody()
            let values = try URL.Query(from: bytes).values
            return try .init(from: KeyValueDecoder(values))
        default:
            throw Error.unsupportedMediaType
        }
    }
}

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
