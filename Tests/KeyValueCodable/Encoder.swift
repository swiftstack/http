import Testing

@testable import HTTP

@Test("KeyedEncoder")
private func keyedEncoder() async throws {
    struct Model: Encodable {
        let first: String
        let second: String
    }
    let encoder = KeyValueEncoder()
    let values = try encoder.encode(Model(first: "one", second: "two"))
    #expect(values["first"] == "one")
    #expect(values["second"] == "two")
}

@Test("SingleValueEncoder")
private func singleValueEncoder() async throws {
    let encoder = KeyValueEncoder()
    let values = try encoder.encode(42)
    #expect(values["integer"] == "42")
}
