extension Request {
    public enum Method: Sendable {
        case get
        case head
        case post
        case put
        case delete
        case options
    }
}
