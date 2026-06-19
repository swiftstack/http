import Testing
import Stream

@testable import HTTP

@Test("Server")
private func server() async throws {
    let server = try #require(try Server(host: "127.0.0.1", port: 4001))

    server.route("/test", for: [.get]) {
        return Response(status: .ok)
    }

    let request = "GET /test HTTP/1.1\r\n\r\n"
    let inputStream = MemoryStream([UInt8](request.utf8))
    let outputStream = MemoryStream()

    try? await server.process(
        inputStream: .init(baseStream: inputStream),
        outputStream: .init(baseStream: outputStream))

    let expected = "HTTP/1.1 200 OK\r\nContent-Length: 0\r\n\r\n"
    let response = outputStream.stringValue
    #expect(response == expected)
}

@Test("Expect")
private func expect() async throws {
    let server = try #require(try Server(host: "127.0.0.1", port: 4002))

    struct User: Decodable {
        let name: String
    }

    server.route("/test", for: [.post]) { (_: User) in
        return Response(status: .ok)
    }

    let request =
        "POST /test HTTP/1.1\r\n" +
        "Content-Length: 9\r\n" +
        "Content-Type: application/x-www-form-urlencoded\r\n" +
        "Expect: 100-continue\r\n" +
        "\r\n"
    let body = "name=tony"

    let inputStream = MemoryStream(request + body)
    let outputStream = MemoryStream()

    try? await server.process(
        inputStream: .init(baseStream: inputStream),
        outputStream: .init(baseStream: outputStream))

    let expectedContinue =
        "HTTP/1.1 100 Continue\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n"
    let expectedResponse =
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n"
    let expected = expectedContinue + expectedResponse
    let response = outputStream.stringValue
    #expect(response == expected)
}

@Test("BufferSize")
private func bufferSize() async throws {
    let server = try Server(
        host: "0.0.0.0",
        port: 4003)

    server.bufferSize = 16384
    #expect(server.bufferSize == 16384)
}

@Test("Description")
private func description() async throws {
    let server = try Server(
        host: "127.0.0.1",
        port: 4004)

    #expect(server.address == "http://127.0.0.1:4004")
}
