import Testing
import Stream

@testable import HTTP

@Test("Basic")
private func basic() async throws {
    let stream = InputByteStream("Basic sYbe7s3c73Tt0k3n")
    let basic = try await Request.Authorization.decode(from: stream)
    #expect(basic == .basic(credentials: "sYbe7s3c73Tt0k3n"))
}

@Test("Bearer")
private func bearer() async throws {
    let stream = InputByteStream("Bearer sYbe7s3c73Tt0k3n")
    let bearer = try await Request.Authorization.decode(from: stream)
    #expect(bearer == .bearer(credentials: "sYbe7s3c73Tt0k3n"))
}

@Test("Token")
private func token() async throws {
    let stream = InputByteStream("Token sYbe7s3c73Tt0k3n")
    let token = try await Request.Authorization.decode(from: stream)
    #expect(token == .token(credentials: "sYbe7s3c73Tt0k3n"))
}

@Test("Custom")
private func custom() async throws {
    let stream = InputByteStream("Custom sYbe7s3c73Tt0k3n")
    let custom = try await Request.Authorization.decode(from: stream)
    #expect(custom == .custom(
        scheme: "Custom", credentials: "sYbe7s3c73Tt0k3n"))
}

@Test("Lowercased")
private func lowercased() async throws {
    let stream = InputByteStream("token sYbe7s3c73Tt0k3n")
    let token = try await Request.Authorization.decode(from: stream)
    #expect(token == .token(credentials: "sYbe7s3c73Tt0k3n"))
}
