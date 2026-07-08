import Foundation

// 列挙型(enum)を使うことで、誤ってインスタンス化されるのを防ぐプロの設計
enum APIConfig {
    
    // ベースとなるURLを自動判定して返す計算プロパティ
    static var baseURL: String {
        #if DEBUG
        return "https://shortbook-backend.onrender.com"
        #else
        //🚀 本番環境（App Storeに提出したアプリでは自動でこちらになる）
        // Renderで動かしている本番Goサーバーへアクセスする
        
        return"https://shortbook-backend.onrender.com"
        #endif
    }
}
