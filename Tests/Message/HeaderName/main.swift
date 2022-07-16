import Test

@testable import HTTP

await Test("HeaderName") {
    let name = HeaderName("Content-Length")
    expect(name == HeaderName("Content-Length"))
    expect(name == HeaderName("content-length"))
}

await Test("HeaderNameDescription") {
    let name = HeaderName("Content-Length")
    expect(name.description == "Content-Length")
}
