import URL
import Testing
import Stream

@testable import HTTP

// MARK: Start line

@Test("Get")
private func get() async throws {
    let stream = InputByteStream("GET /test HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.method == Request.Method.get)
}

@Test("Head")
private func head() async throws {
    let stream = InputByteStream("HEAD /test HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.method == Request.Method.head)
}

@Test("Post")
private func post() async throws {
    let stream = InputByteStream("POST /test HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.method == Request.Method.post)
}

@Test("Put")
private func put() async throws {
    let stream = InputByteStream("PUT /test HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.method == Request.Method.put)
}

@Test("Delete")
private func delete() async throws {
    let stream = InputByteStream("DELETE /test HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.method == Request.Method.delete)
}

@Test("Version")
private func version() async throws {
    let stream = InputByteStream("GET /test HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.version == Version.oneOne)
}

@Test("Url")
private func url() async throws {
    let stream = InputByteStream(
        "GET /test?k1=v1&k2=v2#fragment HTTP/1.1\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.url.path == "/test")
    #expect(request.url.query?.values == ["k1": "v1", "k2": "v2"])
    #expect(request.url.fragment == "fragment")
}

@Test("InvalidRequest")
private func invalidRequest() async throws {
    let stream = InputByteStream("GET\r\n\r\n")
    await #expect(throws: Error.invalidStartLine) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidRequest2")
private func invalidRequest2() async throws {
    let stream = InputByteStream("GET \r\n\r\n")
    await #expect(throws: Error.invalidStartLine) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidMethod")
private func invalidMethod() async throws {
    let stream = InputByteStream("BAD /test HTTP/1.1\r\n\r\n")
    await #expect(throws: Error.invalidMethod) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidVersion")
private func invalidVersion() async throws {
    let stream = InputByteStream("GET /test HTTP/0.1\r\n\r\n")
    await #expect(throws: Error.invalidVersion) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidVersion2")
private func invalidVersion2() async throws {
    let stream = InputByteStream("GET /test HTTP/1.1WUT\r\n\r\n")
    await #expect(throws: Error.invalidRequest) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidVersion3")
private func invalidVersion3() async throws {
    let stream = InputByteStream("GET /test HTTP/1.")
    await #expect(throws: Error.unexpectedEnd) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidVersion4")
private func invalidVersion4() async throws {
    let stream = InputByteStream("GET /test HTPP/1.1\r\n\r\n")
    await #expect(throws: Error.invalidVersion) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidEnd")
private func invalidEnd() async throws {
    let stream = InputByteStream("GET /test HTTP/1.1\r\n")
    await #expect(throws: Error.unexpectedEnd) {
        try await Request.decode(from: stream)
    }
}

// MARK: Headers

@Test("HostHeader")
private func hostHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Host: 0.0.0.0:5000\r\n" +
        "\r\n")
    let expected = URL.Host(address: "0.0.0.0", port: 5000)
    let request = try await Request.decode(from: stream)
    #expect(request.host == expected)
}

@Test("HostDomainHeader")
private func hostDomainHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Host: domain.com:5000\r\n" +
        "\r\n")
    let expected = URL.Host(address: "domain.com", port: 5000)
    let request = try await Request.decode(from: stream)
    #expect(request.host == expected)
}

@Test("HostEncodedHeader")
private func hostEncodedHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Host: xn--d1acufc.xn--p1ai:5000\r\n" +
        "\r\n")
    let expected = URL.Host(address: "домен.рф", port: 5000)
    let request = try await Request.decode(from: stream)
    #expect(request.host == expected)
}

@Test("UserAgentHeader")
private func userAgentHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "User-Agent: Mozilla/5.0\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.userAgent == "Mozilla/5.0")
}

@Test("AcceptHeader")
private func acceptHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Accept: text/html,application/xml;q=0.9,*/*;q=0.8\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.accept == [
        Request.Accept(.text(.html), priority: 1.0),
        Request.Accept(.application(.xml), priority: 0.9),
        Request.Accept(.any, priority: 0.8)
    ])
}

@Test("AcceptLanguageHeader")
private func acceptLanguageHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Accept-Language: en-US,en;q=0.5\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.acceptLanguage == [
        Request.AcceptLanguage(.enUS, priority: 1.0),
        Request.AcceptLanguage(.en, priority: 0.5)
    ])
}

@Test("AcceptEncodingHeader")
private func acceptEncodingHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Accept-Encoding: gzip, deflate\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.acceptEncoding == [.gzip, .deflate])
}

@Test("AcceptCharset")
private func acceptCharset() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Accept-Charset: ISO-8859-1,utf-7,utf-8;q=0.7,*;q=0.7\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    let expectedAcceptCharset = [
        Request.AcceptCharset(.isoLatin1),
        Request.AcceptCharset(.custom("utf-7")),
        Request.AcceptCharset(.utf8, priority: 0.7),
        Request.AcceptCharset(.any, priority: 0.7)
    ]
    #expect(request.acceptCharset == expectedAcceptCharset)
}

@Test("AcceptCharsetSpaceSeparator")
private func acceptCharsetSpaceSeparator() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Accept-Charset: ISO-8859-1, utf-8\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    let expectedAcceptCharset = [
        Request.AcceptCharset(.isoLatin1),
        Request.AcceptCharset(.utf8)
    ]
    #expect(request.acceptCharset == expectedAcceptCharset)
}

@Test("Authorization")
private func authorization() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Authorization: Basic QWxhZGRpbjpvcGVuIHNlc2FtZQ==\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    let expected: Request.Authorization = .basic(
        credentials: "QWxhZGRpbjpvcGVuIHNlc2FtZQ==")
    #expect(request.authorization == expected)
}

@Test("CustomHeader")
private func customHeader() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "User: guest\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.headers["User"] == "guest")
}

@Test("TwoHeaders")
private func twoHeaders() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Host: 0.0.0.0:5000\r\n" +
        "User-Agent: Mozilla/5.0\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.host == URL.Host(address: "0.0.0.0", port: 5000))
    #expect(request.userAgent == "Mozilla/5.0")
}

@Test("TwoHeadersOptionalSpaces")
private func twoHeadersOptionalSpaces() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Host:0.0.0.0:5000\r\n" +
        "User-Agent: Mozilla/5.0 \r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.host == URL.Host(address: "0.0.0.0", port: 5000))
    #expect(request.userAgent == "Mozilla/5.0")
}

@Test("InvalidHeaderColon")
private func invalidHeaderColon() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "User-Agent; Mozilla/5.0\r\n" +
        "\r\n")
    await #expect(throws: Error.invalidHeaderName) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidHeaderEnd")
private func invalidHeaderEnd() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "User-Agent: Mozilla/5.0\n\n")
    await #expect(throws: Error.unexpectedEnd) {
        try await Request.decode(from: stream)
    }
}

@Test("InvalidHeaderName")
private func invalidHeaderName() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "See-🙈-Evil: No\r\n" +
        "\r\n")
    await #expect(throws: Error.invalidHeaderName) {
        try await Request.decode(from: stream)
    }
}

@Test("HeaderName")
private func headerName() async throws {
    let headerName = HeaderName(extendedGraphemeClusterLiteral: "Host")
    let headerName2 = HeaderName(unicodeScalarLiteral: "Host")
    #expect(headerName == headerName2)
}

@Test("UnexpectedEnd")
private func unexpectedEnd() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Header: Value\r\n")
    await #expect(throws: Error.unexpectedEnd) {
        try await Request.decode(from: stream)
    }
}

@Test("ContentType")
private func contentType() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Type: application/x-www-form-urlencoded\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(
        request.contentType
        ==
        ContentType(mediaType: .application(.formURLEncoded))
    )
}

@Test("ContentTypeCharset")
private func contentTypeCharset() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Type: text/plain; charset=utf-8\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(
        request.contentType
        ==
        ContentType(mediaType: .text(.plain), charset: .utf8)
    )
}

@Test("ContentTypeEmptyCharset")
private func contentTypeEmptyCharset() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Type: text/plain;\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    await #expect(throws: Error.invalidContentTypeHeader) {
        try await Request.decode(from: stream)
    }
}

@Test("ContentTypeBoundary")
private func contentTypeBoundary() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Type: multipart/form-data; boundary=---\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    let boundary = try Boundary("---")
    #expect(
        request.contentType
        ==
        ContentType(
            multipart: .formData,
            boundary: boundary)
    )
}

@Test("ContentTypeEmptyBoundary")
private func contentTypeEmptyBoundary() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Type: multipart/form-data;\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    await #expect(throws: Error.invalidBoundary) {
        try await Request.decode(from: stream)
    }
}

@Test("ContentLength")
private func contentLength() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Length: 0\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.contentLength == 0)
}

@Test("ContentEncoding")
private func contentEncoding() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Length: 0\r\n" +
        "Content-Encoding: gzip\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.contentEncoding == [.gzip])
}

@Test("KeepAliveFalse")
private func keepAliveFalse() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Connection: Close\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(!request.shouldKeepAlive)
}

@Test("KeepAliveTrue")
private func keepAliveTrue() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Connection: Keep-Alive\r\n" +
        "Keep-Alive: 300\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.shouldKeepAlive)
    #expect(request.keepAlive == 300)
}

@Test("TransferEncodingChunked")
private func transferEncodingChunked() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "0\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.transferEncoding == [.chunked])
}

@Test("Cookies")
private func cookies() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Cookie: username=tony\r\n" +
        "Cookie: lang=aurebesh\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.cookies == [
        Cookie(name: "username", value: "tony"),
        Cookie(name: "lang", value: "aurebesh")
    ])
}

@Test("CookiesJoined")
private func cookiesJoined() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Cookie: username=tony; lang=aurebesh\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.cookies == [
        Cookie(name: "username", value: "tony"),
        Cookie(name: "lang", value: "aurebesh")
    ])
}

@Test("CookiesNoSpace")
private func cookiesNoSpace() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Cookie: username=tony;lang=aurebesh\r\n" +
        "\r\n")
    await #expect(throws: Error.invalidRequest) {
        try await Request.decode(from: stream)
    }
}

@Test("CookiesTrailingSemicolon")
private func cookiesTrailingSemicolon() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Cookie: username=tony;\r\n" +
        "\r\n")
    await #expect(throws: Error.invalidRequest) {
        try await Request.decode(from: stream)
    }
}

@Test("Escaped")
private func escaped() async throws {
    let escapedUrl = "/%D0%BF%D1%83%D1%82%D1%8C" +
    "?%D0%BA%D0%BB%D1%8E%D1%87" +
    "=%D0%B7%D0%BD%D0%B0%D1%87%D0%B5%D0%BD%D0%B8%D0%B5" +
    "#%D1%84%D1%80%D0%B0%D0%B3%D0%BC%D0%B5%D0%BD%D1%82"
    let stream = InputByteStream("GET \(escapedUrl) HTTP/1.1\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.url == "/путь?ключ=значение")
    #expect(request.url.fragment == "фрагмент")
}

@Test("Expect")
private func expect() async throws {
    let stream = InputByteStream(
        "PUT / HTTP/1.1\r\n" +
        "Expect: 100-continue\r\n" +
        "\r\n")
    let request = try await Request.decode(from: stream)
    #expect(request.expect == .continue)
}

// MARK: Body

@Test("BodyContentLength")
private func bodyContentLength() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Content-Length: 5\r\n" +
        "\r\n" +
        "Hello")
    let request = try await Request.decode(from: stream)
    #expect(request.contentLength == 5)
    #expect(try await request.readBody() == ASCII("Hello"))
}

@Test("BodyChunked")
private func bodyChunked() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "5\r\nHello\r\n" +
        "0\r\n\r\n")
    let request = try await Request.decode(from: stream)
    #expect(try await request.readBody() == ASCII("Hello"))
}

@Test("BodyChunkedInvalidSizeSeparator")
private func bodyChunkedInvalidSizeSeparator() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "5\rHello\r\n" +
        "0\r\n\r\n")
    let request = try await Request.decode(from: stream)
    await #expect(throws: Error.invalidRequest) {
        _ = try await request.readBody()
    }
}

@Test("BodyChunkedNoSizeSeparator")
private func bodyChunkedNoSizeSeparator() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "5 Hello\r\n" +
        "0\r\n\r\n")
    let request = try await Request.decode(from: stream)
    await #expect(throws: Error.invalidRequest) {
        _ = try await request.readBody()
    }
}

@Test("BodyChunkedMissingLineEnd")
private func bodyChunkedMissingLineEnd() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "5\r\nHello\r\n" +
        "0\r\n")
    let request = try await Request.decode(from: stream)
    await #expect(throws: Error.unexpectedEnd) {
        _ = try await request.readBody()
    }
}

@Test("BodyChunkedInvalidBody")
private func bodyChunkedInvalidBody() async throws {
    let stream = InputByteStream(
        "GET / HTTP/1.1\r\n" +
        "Transfer-Encoding: chunked\r\n" +
        "\r\n" +
        "5\r\nHello")
    let request = try await Request.decode(from: stream)
    await #expect(throws: Error.unexpectedEnd) {
        _ = try await request.readBody()
    }
    }
