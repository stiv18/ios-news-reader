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
