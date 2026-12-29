import Foundation
import Testing
@testable import NewsCore

@Test func decodesCompleteStoryJSON() throws {
    let json = """
    {
        "id": 12345,
        "title": "A valid Hacker News story",
        "by": "alice",
        "score": 42,
        "time": 1700000000,
        "url": "https://example.com/article"
    }
    """

    let data = Data(json.utf8)
    let story = try JSONDecoder().decode(Story.self, from: data)

    #expect(story.id == 12345)
    #expect(story.title == "A valid Hacker News story")
    #expect(story.author == "alice")
    #expect(story.score == 42)
    #expect(story.createdAt == Date(timeIntervalSince1970: 1700000000))
    #expect(story.url == URL(string: "https://example.com/article") )
}

@Test func decodesStoryJSONWithoutURL() throws {
    let json = """
    {
        "id": 67890,
        "title": "A story without a URL",
        "by": "bob",
        "score": 7,
        "time": 1700000123
    }
    """

    let data = Data(json.utf8)
    let story = try JSONDecoder().decode(Story.self, from: data)

    #expect(story.id == 67890)
    #expect(story.url == nil)
}

@Test func decodesMalformedURLAsNil() throws {
    let json = """
    {
        "id": 11111,
        "title": "A story with a malformed URL",
        "by": "carol",
        "score": 18,
        "time": 1700000456,
        "url": "http://[invalid-host"
    }
    """

    let data = Data(json.utf8)
    let story = try JSONDecoder().decode(Story.self, from: data)

    #expect(story.id == 11111)
    #expect(story.url == nil)
}

private actor MockHTTPClient: HTTPClient {
    let data: Data
    let response: URLResponse

    init(data: Data, response: URLResponse) {
        self.data = data
        self.response = response
    }

    func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        (data, response)
    }
}

private func makeHTTPResponse(statusCode: Int) throws -> HTTPURLResponse {
    let url = URL(string: "https://hacker-news.firebaseio.com")
    guard let url,
          let response = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: nil
          ) else {
        throw HackerNewsError.invalidResponse(statusCode: 0)
    }
    return response
}

@Test func fetchesTopStoryIDsFromHTTPClient() async throws {
    let data = Data("[1, 42, 100]".utf8)
    let mock = MockHTTPClient(data: data, response: try makeHTTPResponse(statusCode: 200))
    let client = HackerNewsClient(httpClient: mock)

    let ids = try await client.fetchTopStoryIDs()

    #expect(ids == [1, 42, 100])
}

@Test func fetchesStoryFromHTTPClient() async throws {
    let json = """
    {
        "id": 42,
        "title": "A fetched story",
        "by": "dana",
        "score": 99,
        "time": 1700000999,
        "url": "https://example.com/story"
    }
    """
    let mock = MockHTTPClient(
        data: Data(json.utf8),
        response: try makeHTTPResponse(statusCode: 200)
    )
    let client = HackerNewsClient(httpClient: mock)

    let story = try await client.fetchStory(id: 42)

    #expect(story.id == 42)
    #expect(story.title == "A fetched story")
    #expect(story.author == "dana")
    #expect(story.url?.absoluteString == "https://example.com/story")
}

@Test func fetchThrowsInvalidResponseForNonSuccessStatus() async throws {
    let mock = MockHTTPClient(
        data: Data("{}".utf8),
        response: try makeHTTPResponse(statusCode: 500)
    )
    let client = HackerNewsClient(httpClient: mock)

    do {
        _ = try await client.fetchTopStoryIDs()
        Issue.record("Expected invalid response error")
    } catch let error as HackerNewsError {
        #expect(error == .invalidResponse(statusCode: 500))
    }
}

@Test func fetchThrowsDecodingFailedForMalformedJSON() async throws {
    let mock = MockHTTPClient(
        data: Data("not valid JSON".utf8),
        response: try makeHTTPResponse(statusCode: 200)
    )
    let client = HackerNewsClient(httpClient: mock)

    do {
        _ = try await client.fetchTopStoryIDs()
        Issue.record("Expected decoding error")
    } catch let error as HackerNewsError {
        #expect(error == .decodingFailed)
    }
}
