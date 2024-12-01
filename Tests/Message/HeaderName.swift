import Testing

@testable import HTTP

@Test("HeaderName")
private func headerName() async throws {
    let name = HeaderName("Content-Length")
    #expect(name == HeaderName("Content-Length"))
    #expect(name == HeaderName("content-length"))
}

@Test("HeaderNameDescription")
private func headerNameDescription() async throws {
    let name = HeaderName("Content-Length")
    #expect(name.description == "Content-Length")
}
