import Testing

@testable import HTTP

@Test("Request")
private func request() async throws {
    let request = Request(url: "/", method: .get)
    #expect(request.method == .get)
    #expect(request.url.path == "/")
}

@Test("DefaultRequest")
private func defaultRequest() async throws {
    let request = Request()
    #expect(request.method == .get)
    #expect(request.url.path == "/")
}

@Test("DefaultMethod")
private func defaultMethod() async throws {
    let request = Request(url: "/")
    #expect(request.method == .get)
    #expect(request.url.path == "/")
}

@Test("DefaultURL")
private func defaultURL() async throws {
    let request = Request(method: .get)
    #expect(request.method == .get)
    #expect(request.url.path == "/")
}

@Test("FromString")
private func fromString() async throws {
    let request = Request(url: "/test?query=true")
    #expect(request.url.path == "/test")
    #expect(request.url.query == ["query": "true"])
}
