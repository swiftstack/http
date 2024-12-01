public enum MediaType: Equatable, Sendable {
    case application(ApplicationSubtype)
    case audio(AudioSubtype)
    case image(ImageSubtype)
    case multipart(MultipartSubtype)
    case text(TextSubtype)
    case video(VideoSubtype)
    case any
}

public enum ApplicationSubtype: Sendable {
    case json
    case javascript
    case formURLEncoded
    case stream
    case pdf
    case zip
    case gzip
    case xgzip
    case xml
    case xhtml
    case any
}

public enum AudioSubtype: Sendable {
    case mp4
    case aac
    case mpeg
    case webm
    case vorbis
    case any
}

public enum ImageSubtype: Sendable {
    case gif
    case jpeg
    case png
    case apng
    case svg
    case svgXML
    case tiff
    case webp
    case any
}

public enum MultipartSubtype: Sendable {
    case formData
    case any
}

public enum TextSubtype: Sendable {
    case css
    case csv
    case html
    case plain
    case php
    case xml
    case any
}

public enum VideoSubtype: Sendable {
    case mpeg
    case mp4
    case ogg
    case quicktime
    case webm
    case any
}
