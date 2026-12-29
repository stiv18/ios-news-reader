import SwiftUI
import NewsCore

struct StoriesListView: View {
    @State private var viewModel = StoriesViewModel()

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.state {
                case .idle, .loading:
                    ProgressView("Caricamento…")
                case .loaded(let stories):
                    List(stories) { story in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(story.title)
                                .font(.headline)

                            HStack {
                                Text("\(story.score) punti")
                                Text("•")
                                Text("di \(story.author)")
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)

                            if let url = story.url,
                               let host = url.host {
                                Link(host, destination: url)
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                case .error(let message):
                    VStack(spacing: 16) {
                        Text("Si è verificato un errore")
                            .font(.headline)
                        Text(message)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                        Button("Riprova") {
                            Task {
                                await viewModel.loadTopStories()
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                }
            }
            .navigationTitle("Hacker News")
            .task {
                await viewModel.loadTopStories()
            }
            .refreshable {
                await viewModel.loadTopStories()
            }
        }
    }
}

#Preview {
    StoriesListView()
}
