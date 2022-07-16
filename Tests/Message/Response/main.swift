import Test

@testable import HTTP

await Test("Response") {
    let response = Response(status: .ok)
    expect(response.status == .ok)
    expect(response.contentType == nil)
}

await Test("DefaultStatus") {
    let response = Response()
    expect(response.status == .ok)
    expect(response.contentType == nil)
}

await Test("ContentType") {
    let response = Response(status: .ok, bytes: [], contentType: .json)
    expect(response.contentType == .json)
}

await Test("Bytes") {
    _ = Response(status: .ok, bytes: [], contentType: .stream)
    _ = Response(bytes: [], contentType: .stream)
    _ = Response(bytes: [])
}

await Test("String") {
    _ = Response(status: .ok, string: "", contentType: .text)
    _ = Response(string: "", contentType: .text)
    _ = Response(string: "")
}

await Test("XML") {
    _ = Response(status: .ok, xml: "")
    _ = Response(xml: "")
}

await Test("HTML") {
    _ = Response(status: .ok, html: "")
    _ = Response(html: "")
}

await Test("JavaScript") {
    _ = Response(status: .ok, javascript: "")
    _ = Response(javascript: "")
}
