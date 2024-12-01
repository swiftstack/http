import Testing

@testable import HTTP

@Test("Response")
private func response() async throws {
    let response = Response(status: .ok)
    #expect(response.status == .ok)
    #expect(response.contentType == nil)
}

@Test("DefaultStatus")
private func defaultStatus() async throws {
    let response = Response()
    #expect(response.status == .ok)
    #expect(response.contentType == nil)
}

@Test("ContentType")
private func contentType() async throws {
    let response = Response(status: .ok, bytes: [], contentType: .json)
    #expect(response.contentType == .json)
}

@Test("Bytes")
private func bytes() async throws {
    _ = Response(status: .ok, bytes: [], contentType: .stream)
    _ = Response(bytes: [], contentType: .stream)
    _ = Response(bytes: [])
}

@Test("String")
private func string() async throws {
    _ = Response(status: .ok, string: "", contentType: .text)
    _ = Response(string: "", contentType: .text)
    _ = Response(string: "")
}

@Test("XML")
private func xml() async throws {
    _ = Response(status: .ok, xml: "")
    _ = Response(xml: "")
}

@Test("HTML")
private func html() async throws {
    _ = Response(status: .ok, html: "")
    _ = Response(html: "")
}

@Test("JavaScript")
private func javaScript() async throws {
    _ = Response(status: .ok, javascript: "")
    _ = Response(javascript: "")
}
