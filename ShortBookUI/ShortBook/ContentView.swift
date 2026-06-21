import SwiftUI

// --- 1. サーバーから受け取るデータの形 ---
struct FetchedStory: Codable, Identifiable {
    let id: Int
    let title: String
    let target: String
    let content: String
    
    enum CodingKeys: String, CodingKey {
        case id = "ID"
        case title = "Title"
        case target = "Target"
        case content = "Content"
    }
    
    var readTime: String {
        return "1 min read"
    }
}

// --- 2. サーバーと通信する「通信兵」クラス ---
class StoryViewModel: ObservableObject {
    @Published var stories: [FetchedStory] = []
    
    func fetchStories() {
        guard let url = URL(string: "https://shortbook-api-296820034388.asia-northeast1.run.app/stories") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data {
                DispatchQueue.main.async {
                    do {
                        self.stories = try JSONDecoder().decode([FetchedStory].self, from: data)
                    } catch {
                        print("データの解析に失敗しました: \(error)")
                    }
                }
            }
        }.resume()
    }
}

// --- 3. ホーム画面（Dark Theme First） ---
struct ContentView: View {
    @StateObject var viewModel = StoryViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                // 背景を完全な黒に
                Color.black.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    if viewModel.stories.isEmpty {
                        VStack(spacing: 16) {
                            ProgressView()
                                .tint(.white)
                            Text("物語を読み込んでいます...")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 150)
                    } else {
                        LazyVStack(spacing: 20) {
                            ForEach(viewModel.stories) { story in
                                NavigationLink(destination: StoryDetailView(story: story)) {
                                    StoryCardView(story: story)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.vertical, 20)
                    }
                }
            }
            .navigationTitle("ShortBook")
            // ナビゲーションバーもダークモードに強制
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                viewModel.fetchStories()
            }
        }
        // アプリ全体をダークモードに強制
        .preferredColorScheme(.dark)
    }
}

// --- 4. カードUI（Typography主役 ＆ グラスモーフィズム） ---
struct StoryCardView: View {
    let story: FetchedStory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(story.target)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.gray)
                    .textCase(.uppercase)
                    // トラッキング（文字間隔）を広げて洗練された印象に
                    .tracking(1.5)
                
                Spacer()
                
                Text(story.readTime)
                    .font(.caption2)
                    .foregroundColor(.gray.opacity(0.6))
            }
            
            Text(story.title)
                // タイトルにセリフ体（明朝体風）を採用し、物語の重厚感を演出
                .font(.system(size: 24, weight: .black, design: .serif))
                .foregroundColor(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            
            Text(story.content)
                .font(.body)
                .foregroundColor(Color(white: 0.7))
                .lineLimit(3)
                .lineSpacing(6)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        // カードの背景：かすかなダークグレー ＋ すりガラス効果
        .background(Color(white: 0.08))
        .cornerRadius(16)
        // わずかな白いボーダーラインでカードの輪郭をシャープに浮かび上がらせる
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }
}

// --- 5. 読書画面（没入型ダークリーダー） ---
struct StoryDetailView: View {
    let story: FetchedStory
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(story.target)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                            .textCase(.uppercase)
                            .tracking(2)
                        
                        Text(story.title)
                            .font(.system(size: 32, weight: .black, design: .serif))
                            .foregroundColor(.white)
                            .lineSpacing(4)
                    }
                    .padding(.top, 40)
                    
                    Text(story.content)
                        // 本編もセリフ体。長文を読ませるため、真っ白ではなく目に優しいオフホワイトに
                        .font(.system(size: 18, weight: .regular, design: .serif))
                        .lineSpacing(14)
                        .foregroundColor(Color(white: 0.85))
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ContentView()
}
