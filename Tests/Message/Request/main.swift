import Test

@testable import HTTP

await Test("Request") {
    let request = Request(url: "/", method: .get)
    expect(request.method == .get)
    expect(request.url.path == "/")
}

await Test("DefaultRequest") {
    let request = Request()
    expect(request.method == .get)
    expect(request.url.path == "/")
}

await Test("DefaultMethod") {
    let request = Request(url: "/")
    expect(request.method == .get)
    expect(request.url.path == "/")
}

await Test("DefaultURL") {
    let request = Request(method: .get)
    expect(request.method == .get)
    expect(request.url.path == "/")
}

await Test("FromString") {
    let request = Request(url: "/test?query=true")
    expect(request.url.path == "/test")
    expect(request.url.query == ["query" : "true"])
}
