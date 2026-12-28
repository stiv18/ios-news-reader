import Foundation

public struct Story: Codable, Identifiable, Equatable, Sendable {
    public let id: Int
    public let title: String
    public let author: String
    public let score: Int
    public let createdAt: Date
    public let url: URL?

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case author = "by"
        case score
        case createdAt = "time"
        case url
    }

    public init(
        id: Int,
        title: String,
        author: String,
        score: Int,
        createdAt: Date,
        url: URL?
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.score = score
        self.createdAt = createdAt
        self.url = url
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(Int.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        author = try container.decode(String.self, forKey: .author)
        score = try container.decode(Int.self, forKey: .score)

        let unixTimestamp = try container.decode(TimeInterval.self, forKey: .createdAt)
        createdAt = Date(timeIntervalSince1970: unixTimestamp)

        let urlString: String?
        do {
            urlString = try container.decodeIfPresent(String.self, forKey: .url)
        } catch {
            urlString = nil
        }

        if let urlString,
           let decodedURL = URL(string: urlString),
           let scheme = decodedURL.scheme,
           let host = decodedURL.host,
           !scheme.isEmpty,
           !host.isEmpty {
            url = decodedURL
        } else {
            url = nil
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(author, forKey: .author)
        try container.encode(score, forKey: .score)
        try container.encode(createdAt.timeIntervalSince1970, forKey: .createdAt)
        try container.encodeIfPresent(url?.absoluteString, forKey: .url)
    }
}
