import Testing
import Stream

@testable import HTTP
import struct Foundation.Date

@Test("Ok")
private func ok() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.status == .ok)
}

@Test("NotFound")
private func notFound() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 404 Not Found\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.status == .notFound)
}

@Test("Moved")
private func moved() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 301 Moved Permanently\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.status == .moved)
}

@Test("Bad")
private func bad() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 400 Bad Request\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.status == .badRequest)
}

@Test("Unauthorized")
private func unauthorized() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 401 Unauthorized\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.status == .unauthorized)
}

@Test("InternalServerError")
private func internalServerError() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 500 Internal Server Error\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.status == .internalServerError)
}

@Test("ContentLength")
private func contentLength() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.contentLength == 0)
}

@Test("ContentType")
private func contentType() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: text/plain\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.contentType == .text)
}

@Test("Connection")
private func connection() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Connection: close\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.connection == .close)
}

@Test("ContentEncoding")
private func contentEncoding() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Content-Encoding: gzip, deflate\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.contentEncoding == [.gzip, .deflate])
}

@Test("TransferEncoding")
private func transferEncoding() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Transfer-Encoding: gzip, chunked\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.transferEncoding == [.gzip, .chunked])
}

@Test("CustomHeader")
private func customHeader() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "User: guest\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.headers["User"] == "guest")
}

@Test("SetCookie")
private func setCookie() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(name: "username", value: "tony")
    ])
}

@Test("SetCookieExpires")
private func setCookieExpires() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Expires=Wed, 21 Oct 2015 07:28:00 GMT\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(
            name: "username",
            value: "tony",
            expires: Date(timeIntervalSinceReferenceDate: 467105280))
        ])
}

@Test("SetCookieMaxAge")
private func setCookieMaxAge() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Max-Age=42\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(name: "username", value: "tony", maxAge: 42)
    ])
}

@Test("SetCookieHttpOnly")
private func setCookieHttpOnly() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; HttpOnly\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(name: "username", value: "tony", httpOnly: true)
    ])
}

@Test("SetCookieSecure")
private func setCookieSecure() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Secure\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(name: "username", value: "tony", secure: true)
    ])
}

@Test("SetCookieDomain")
private func setCookieDomain() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Domain=somedomain.com\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(
            name: "username",
            value: "tony",
            domain: "somedomain.com")
    ])
}

@Test("SetCookiePath")
private func setCookiePath() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Path=/\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [
        SetCookie(name: "username", value: "tony", path: "/")
    ])
}

@Test("SetCookieManyValues")
private func setCookieManyValues() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Set-Cookie: num=0; Path=/; Max-Age=42; Secure; HttpOnly\r\n" +
        "Set-Cookie: key=value; Secure; HttpOnly\r\n" +
        "Set-Cookie: date=; Expires=Thu, 06-Sep-18 12:41:14 GMT\r\n" +
        "Set-Cookie: date=; Expires=Thu, 06 Sep 2018 12:41:14 GMT\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)

    #expect(
        response.cookies[0]
        ==
        SetCookie(
            name: "num",
            value: "0",
            path: "/",
            maxAge: 42,
            secure: true,
            httpOnly: true))

    #expect(
        response.cookies[1]
        ==
        SetCookie(
            name: "key",
            value: "value",
            secure: true,
            httpOnly: true))

    #expect(
        response.cookies[2]
        ==
        SetCookie(
            name: "date",
            value: "",
            expires: Date(timeIntervalSince1970: 1536237674.0)))

    #expect(
        response.cookies[3]
        ==
        SetCookie(
            name: "date",
            value: "",
            expires: Date(timeIntervalSince1970: 1536237674.0)))
}

@Test("SetCookieEqualSingInTheValue")
private func setCookieEqualSingInTheValue() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Set-Cookie: key=value=\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [.init(name: "key", value: "value=")])
}

@Test("SetCookieSameSite")
private func setCookieSameSite() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Set-Cookie: n=v; SameSite=Lax\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.cookies == [.init(name: "n", value: "v", sameSite: "Lax")])
}

// MARK: Body

@Test("BodyStringResponse")
private func bodyStringResponse() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: text/plain\r\n" +
        "Content-Length: 5\r\n" +
        "\r\n" +
        "Hello")
    let response = try await Response.decode(from: stream)
    #expect(
        response.contentType
        ==
        ContentType(mediaType: .text(.plain)))
    #expect(response.contentLength == 5)
    #expect(try await response.readBody() == ASCII("Hello"))
}

@Test("BodyHtmlResponse")
private func bodyHtmlResponse() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: text/html\r\n" +
        "Content-Length: 13\r\n" +
        "\r\n" +
        "<html></html>")
    let response = try await Response.decode(from: stream)
    #expect(
        response.contentType
        ==
        ContentType(mediaType: .text(.html))
    )
    #expect(response.contentLength == 13)
    #expect(try await response.readBody() == ASCII("<html></html>"))
}

@Test("BodyBytesResponse")
private func bodyBytesResponse() async throws {
    let bytes = ASCII(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: application/stream\r\n" +
        "Content-Length: 3\r\n" +
        "\r\n") + [1, 2, 3]
    let stream = InputByteStream(bytes)
    let response = try await Response.decode(from: stream)
    #expect(
        response.contentType
        ==
        ContentType(mediaType: .application(.stream))
    )
    #expect(response.contentLength == 3)
    #expect(try await response.readBody() == [1, 2, 3])
}

@Test("BodyJsonResponse")
private func bodyJsonResponse() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: application/json\r\n" +
        "Content-Length: 28\r\n" +
        "\r\n" +
        "{'message': 'Hello, World!'}")
    let response = try await Response.decode(from: stream)
    #expect(
        response.contentType
        ==
        ContentType(mediaType: .application(.json))
    )
    #expect(response.contentLength == 28)
    #expect(
        try await response.readBody()
        ==
        ASCII("{'message': 'Hello, World!'}")
    )
}

@Test("BodyZeroContentLenght")
private func bodyZeroContentLenght() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(response.contentLength == 0)
    #expect(try await response.readBody() == [])
}

@Test("BodyChunked")
private func bodyChunked() async throws {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "d\r\n" +
        "Hello, World!\r\n" +
        "0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    #expect(try await response.readBody() == ASCII("Hello, World!"))
}
