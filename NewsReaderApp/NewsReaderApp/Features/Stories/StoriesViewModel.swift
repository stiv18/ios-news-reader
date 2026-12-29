import Foundation
import NewsCore
import Observation

@MainActor
@Observable
final class StoriesViewModel {
    enum State: Equatable {
        case idle
        case loading
        case loaded([Story])
        case error(String)
    }

    private let client: HackerNewsClient
    private(set) var state: State = .idle

    init(client: HackerNewsClient = HackerNewsClient(httpClient: URLSessionHTTPClient())) {
        self.client = client
    }

    func loadTopStories(limit: Int = 20) async {
        state = .loading

        do {
            let storyIDs = try await client.fetchTopStoryIDs()
            let limitedIDs = Array(storyIDs.prefix(max(0, limit)))

            let loadedStories = await withTaskGroup(
                of: (Int, Story?, String?).self,
                returning: [(Int, Story?, String?)].self
            ) { group in
                for (index, id) in limitedIDs.enumerated() {
                    group.addTask { [client] in
                        do {
                            let story = try await client.fetchStory(id: id)
                            return (index, story, nil)
                        } catch {
                            return (index, nil, String(describing: error))
                        }
                    }
                }

                var results: [(Int, Story?, String?)] = []
                for await result in group {
                    results.append(result)
                }
                return results
            }

            let orderedStories = loadedStories
                .sorted { $0.0 < $1.0 }
                .compactMap { $0.1 }

            if !orderedStories.isEmpty {
                state = .loaded(orderedStories)
            } else if let firstError = loadedStories.first(where: { $0.2 != nil })?.2 {
                state = .error(firstError)
            } else {
                state = .loaded([])
            }
        } catch {
            state = .error(String(describing: error))
        }
    }
}
