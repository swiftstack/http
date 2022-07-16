import Test
import Stream

@testable import HTTP
import struct Foundation.Date

await Test("Ok") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.status == .ok)
}

await Test("NotFound") {
    let stream = InputByteStream(
        "HTTP/1.1 404 Not Found\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.status == .notFound)
}

await Test("Moved") {
    let stream = InputByteStream(
        "HTTP/1.1 301 Moved Permanently\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.status == .moved)
}

await Test("Bad") {
    let stream = InputByteStream(
        "HTTP/1.1 400 Bad Request\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.status == .badRequest)
}

await Test("Unauthorized") {
    let stream = InputByteStream(
        "HTTP/1.1 401 Unauthorized\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.status == .unauthorized)
}

await Test("InternalServerError") {
    let stream = InputByteStream(
        "HTTP/1.1 500 Internal Server Error\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.status == .internalServerError)
}


await Test("ContentLength") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.contentLength == 0)
}

await Test("ContentType") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: text/plain\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.contentType == .text)
}

await Test("Connection") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Connection: close\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.connection == .close)
}

await Test("ContentEncoding") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Content-Encoding: gzip, deflate\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.contentEncoding == [.gzip, .deflate])
}

await Test("TransferEncoding") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Transfer-Encoding: gzip, chunked\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.transferEncoding == [.gzip, .chunked])
}

await Test("CustomHeader") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "User: guest\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.headers["User"] == "guest")
}

await Test("SetCookie") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(name: "username", value: "tony")
    ])
}

await Test("SetCookieExpires") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Expires=Wed, 21 Oct 2015 07:28:00 GMT\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(
            name: "username",
            value: "tony",
            expires: Date(timeIntervalSinceReferenceDate: 467105280))
        ])
}

await Test("SetCookieMaxAge") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Max-Age=42\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(name: "username", value: "tony", maxAge: 42)
    ])
}

await Test("SetCookieHttpOnly") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; HttpOnly\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(name: "username", value: "tony", httpOnly: true)
    ])
}

await Test("SetCookieSecure") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Secure\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(name: "username", value: "tony", secure: true)
    ])
}

await Test("SetCookieDomain") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Domain=somedomain.com\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(
            name: "username",
            value: "tony",
            domain: "somedomain.com")
    ])
}

await Test("SetCookiePath") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "Set-Cookie: username=tony; Path=/\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [
        SetCookie(name: "username", value: "tony", path: "/")
    ])
}

await Test("SetCookieManyValues") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Set-Cookie: num=0; Path=/; Max-Age=42; Secure; HttpOnly\r\n" +
        "Set-Cookie: key=value; Secure; HttpOnly\r\n" +
        "Set-Cookie: date=; Expires=Thu, 06-Sep-18 12:41:14 GMT\r\n" +
        "Set-Cookie: date=; Expires=Thu, 06 Sep 2018 12:41:14 GMT\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)

    expect(
        response.cookies[0]
        ==
        SetCookie(
            name: "num",
            value: "0",
            path: "/",
            maxAge: 42,
            secure: true,
            httpOnly: true))

    expect(
        response.cookies[1]
        ==
        SetCookie(
            name: "key",
            value: "value",
            secure: true,
            httpOnly: true))

    expect(
        response.cookies[2]
        ==
        SetCookie(
            name: "date",
            value: "",
            expires: Date(timeIntervalSince1970: 1536237674.0)))

    expect(
        response.cookies[3]
        ==
        SetCookie(
            name: "date",
            value: "",
            expires: Date(timeIntervalSince1970: 1536237674.0)))
}

await Test("SetCookieEqualSingInTheValue") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Set-Cookie: key=value=\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [.init(name: "key", value: "value=")])
}

await Test("SetCookieSameSite") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Set-Cookie: n=v; SameSite=Lax\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.cookies == [.init(name: "n", value: "v", sameSite: "Lax")])
}

// MARK: Body

await Test("BodyStringResponse") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: text/plain\r\n" +
        "Content-Length: 5\r\n" +
        "\r\n" +
        "Hello")
    let response = try await Response.decode(from: stream)
    expect(
        response.contentType
        ==
        ContentType(mediaType: .text(.plain)))
    expect(response.contentLength == 5)
    expect(try await response.readBody() == ASCII("Hello"))
}

await Test("BodyHtmlResponse") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: text/html\r\n" +
        "Content-Length: 13\r\n" +
        "\r\n" +
        "<html></html>")
    let response = try await Response.decode(from: stream)
    expect(
        response.contentType
        ==
        ContentType(mediaType: .text(.html))
    )
    expect(response.contentLength == 13)
    expect(try await response.readBody() == ASCII("<html></html>"))
}

await Test("BodyBytesResponse") {
    let bytes = ASCII(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: application/stream\r\n" +
        "Content-Length: 3\r\n" +
        "\r\n") + [1,2,3]
    let stream = InputByteStream(bytes)
    let response = try await Response.decode(from: stream)
    expect(
        response.contentType
        ==
        ContentType(mediaType: .application(.stream))
    )
    expect(response.contentLength == 3)
    expect(try await response.readBody() == [1,2,3])
}

await Test("BodyJsonResponse") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Type: application/json\r\n" +
        "Content-Length: 28\r\n" +
        "\r\n" +
        "{'message': 'Hello, World!'}")
    let response = try await Response.decode(from: stream)
    expect(
        response.contentType
        ==
        ContentType(mediaType: .application(.json))
    )
    expect(response.contentLength == 28)
    expect(try await response.readBody() == ASCII("{'message': 'Hello, World!'}"))
}

await Test("BodyZeroContentLenght") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(response.contentLength == 0)
    expect(try await response.readBody() == [])
}

await Test("BodyChunked") {
    let stream = InputByteStream(
        "HTTP/1.1 200 OK\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "d\r\n" +
        "Hello, World!\r\n" +
        "0\r\n" +
        "\r\n")
    let response = try await Response.decode(from: stream)
    expect(try await response.readBody() == ASCII("Hello, World!"))
}
