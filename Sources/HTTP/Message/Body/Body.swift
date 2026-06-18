import Stream

public enum Body {
    case input(StreamReader)
    case output((StreamWriter) async throws -> Void)

    public static func input(_ bytes: [UInt8]) -> Body {
        .input(MemoryStream(bytes))
    }

    public static func input(_ string: String) -> Body {
        .input(MemoryStream(string))
    }

    public static func output(_ bytes: [UInt8]) -> Body {
        .output({ try await $0.write(bytes) })
    }

    public static func output(_ string: String) -> Body {
        .output({ try await $0.write(string) })
    }
}
