import Foundation

public enum HackerNewsError: Error, Equatable, Sendable {
    case invalidURL
    case invalidResponse(statusCode: Int)
    case decodingFailed
}

public actor HackerNewsClient {
    public static let defaultBaseURL = URL(string: "https://hacker-news.firebaseio.com/v0")

    private let httpClient: any HTTPClient
    private let baseURL: URL

    public init(httpClient: any HTTPClient, baseURL: URL? = nil) {
        self.httpClient = httpClient
        self.baseURL = baseURL
            ?? Self.defaultBaseURL
            ?? URL(fileURLWithPath: "/")
    }

    public func fetchTopStoryIDs() async throws -> [Int] {
        let requestURL = baseURL.appendingPathComponent("topstories.json")
        let (data, response) = try await httpClient.data(for: URLRequest(url: requestURL))
        try validate(response)

        do {
            return try JSONDecoder().decode([Int].self, from: data)
        } catch {
            throw HackerNewsError.decodingFailed
        }
    }

    public func fetchStory(id: Int) async throws -> Story {
        guard id >= 0 else {
            throw HackerNewsError.invalidURL
        }

        let itemURL = baseURL
            .appendingPathComponent("item")
            .appendingPathComponent("\(id).json")
        let (data, response) = try await httpClient.data(for: URLRequest(url: itemURL))
        try validate(response)

        do {
            return try JSONDecoder().decode(Story.self, from: data)
        } catch {
            throw HackerNewsError.decodingFailed
        }
    }

    private func validate(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw HackerNewsError.invalidResponse(statusCode: 0)
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            throw HackerNewsError.invalidResponse(statusCode: httpResponse.statusCode)
        }
    }
}
