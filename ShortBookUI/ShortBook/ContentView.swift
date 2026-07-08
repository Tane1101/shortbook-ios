import SwiftUI

// --- 1. サーバーから受け取るデータの形 ---
struct FetchedStory: Codable, Identifiable {
    let id: Int
    let title: String
    let target: String
    let content: String
    
    //Goから送られてくる良いね状態を受け取る箱
    let isLiked: Bool
    
    enum CodingKeys: String, CodingKey {
        case id = "ID"
        case title = "Title"
        case target = "Target"
        case content = "Content"
        
        //JSONの "is_liked" を Swiftの isLiked に紐付け
        case isLiked = "is_liked"
    }
    
    var readTime: String {
        return "1 min read"
    }
}

// --- 2. サーバーと通信する「通信兵」クラス ---
class StoryViewModel: ObservableObject {
    @Published var stories: [FetchedStory] = []
    @Published var favoriteStories: [FetchedStory] = [] // いいねした物語だけを入れる配列
    
    // すべての物語を取得する
    func fetchStories() {
        guard let url = URL(string: "\(APIConfig.baseURL)/stories") else { return }
        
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
    
    // 本当のバックエンドからいいね一覧を取得する！
    func fetchFavoriteStories() {
        guard let url = URL(string: "\(APIConfig.baseURL)/favorites") else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data {
                DispatchQueue.main.async {
                    do {
                        self.favoriteStories = try JSONDecoder().decode([FetchedStory].self, from: data)
                    } catch {
                        print("いいね一覧の解析に失敗しました: \(error)")
                    }
                }
            }
        }.resume()
    }
    
    //いいねボタンを押した時にバックエンドにPOST送信する！
    func toggleLike(storyId: Int) {
        guard let url = URL(string: "\(APIConfig.baseURL)/favorites/\(storyId)") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST" // POST送信に設定
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            // 通信が終わったら、いいね一覧の画面を「最新の状態」に更新する！
            DispatchQueue.main.async {
                self.fetchFavoriteStories()
            }
        }.resume()
    }
}
// =====================================================
// アプリの土台（インスタ風ボトムタブ）
// =====================================================
struct MainTabView: View {
    var body: some View {
        TabView {
            // タブ1：いつものホーム画面
            ContentView()
                .tabItem {
                    Label("ホーム", systemImage: "house.fill")
                }
            
            // タブ2：新設する「いいね一覧画面」
            FavoriteListView()
                .tabItem {
                    Label("いいね", systemImage: "heart.fill")
                }
        }
        // タブバーの色をダークモードに合わせる
        .tint(.white) // 選択されたタブの色を「白」にする
        .preferredColorScheme(.dark)
    }
}

// --- 3. ホーム画面（元々のContentView） ---
struct ContentView: View {
    @StateObject var viewModel = StoryViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    if viewModel.stories.isEmpty {
                        VStack(spacing: 16) {
                            ProgressView().tint(.white)
                            Text("物語を読み込んでいます...")
                                .font(.subheadline).foregroundColor(.gray)
                        }
                        .padding(.top, 150)
                    } else {
                        LazyVStack(spacing: 20) {
                            ForEach(viewModel.stories) { story in
                                NavigationLink(destination: StoryDetailView(story: story, viewModel: viewModel)) {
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
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                viewModel.fetchStories()
            }
        }
    }
}

// =====================================================
// いいねした作品だけが見れる画面
// =====================================================
struct FavoriteListView: View {
    @StateObject var viewModel = StoryViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                ScrollView {
                    if viewModel.favoriteStories.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "heart.slash")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                            Text("いいねした物語はここに保存されます")
                                .font(.subheadline).foregroundColor(.gray)
                        }
                        .padding(.top, 150)
                    } else {
                        LazyVStack(spacing: 20) {
                            ForEach(viewModel.favoriteStories) { story in
                                NavigationLink(destination: StoryDetailView(story: story, viewModel: viewModel)) {
                                    StoryCardView(story: story)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.vertical, 20)
                    }
                }
            }
            .navigationTitle("お気に入り")
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                // 画面が開いた瞬間に、いいね一覧を読み込む命令
                viewModel.fetchStories() // 元データを取ってきてから
                viewModel.fetchFavoriteStories()
            }
        }
    }
}

// --- 4. カードUI ---
struct StoryCardView: View {
    let story: FetchedStory
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(story.target)
                    .font(.caption).fontWeight(.bold).foregroundColor(.gray).textCase(.uppercase).tracking(1.5)
                Spacer()
                Text(story.readTime)
                    .font(.caption2).foregroundColor(.gray.opacity(0.6))
            }
            
            Text(story.title)
                .font(.system(size: 24, weight: .black, design: .serif)).foregroundColor(.white).lineLimit(2)
            
            Text(story.content)
                .font(.body).foregroundColor(Color(white: 0.7)).lineLimit(3).lineSpacing(6)
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(white: 0.08))
        .cornerRadius(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
        .padding(.horizontal, 16)
    }
}

// --- 5. 読書画面（🔥 ここにハートのいいねボタンを設置！） ---
struct StoryDetailView: View {
    let story: FetchedStory
    @ObservedObject var viewModel: StoryViewModel // ViewModelを監視できるように変更
    @State private var isLiked = false // 画面用のいいね状態管理
    
    //共有用のテキストを生成する計算プロパティ
    var shareText: String{
        return """
            【ShortBook】
            『\(story.title)』
                    対象: \(story.target)
            
            ▼アプリをダウンロードして続きを読む
            https://apps.apple.com/jp/app/shortbook/id1234567890
            """
    }
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 32) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .top) {
                            Text(story.target)
                                .font(.subheadline).fontWeight(.medium).foregroundColor(.gray).textCase(.uppercase).tracking(2)
                            
                            Spacer()
                            
                            HStack(spacing: 20){
                                //シェアボタン(iosネイティブ機能）を追加
                                ShareLink(item: shareText)
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 24))
                                        .foregroundColor(.white)
                            }
                            
                            //追加：X風の「いいね」
                            Button(action: {
                                //1.押した瞬間にネイティブの振動を鳴らす
                                HapticManager .shared.playImpact(style: .medium)
                                
                                //2. 既存のデータ処理や通信処理を行う
                                isLiked.toggle()
                                
                                viewModel.toggleLike(storyId: story.id)
                            }) {
                                Image(systemName: isLiked ? "heart.fill" : "heart")
                                    .font(.system(size: 26))
                                    .foregroundColor(isLiked ? .red : .white)
                                    .padding(8)
                            }
                        }
                        
                        Text(story.title)
                            .font(.system(size: 32, weight: .black, design: .serif)).foregroundColor(.white).lineSpacing(4)
                    }
                    .padding(.top, 40)
                    
                    Text(story.content)
                        .font(.system(size: 18, weight: .regular, design: .serif)).lineSpacing(14).foregroundColor(Color(white: 0.85))
                    
                    Spacer(minLength: 80)
                }
                .padding(.horizontal, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        //画面が開いた瞬間にGoのデータを反映させる
        .onAppear{
            self.isLiked = story.isLiked
        }
    }
}

// --- 6. アプリ起動時の設定 ---
// 🔥 アプリの起動画面を MainTabView に切り替えるためのプレビュー設定
#Preview {
    MainTabView()
}
