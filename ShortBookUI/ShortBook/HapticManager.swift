import UIKit

//final修飾子で継承を禁止し、予期せぬ改修を防ぐ（セキュリティ・安全性の基本）
final class HapticManager{
    
    //シングルトンパターン：アプリ内でインスタンスを一つに保ちメモリを節約
    static let shared = HapticManager()
    
    private init(){}//外部からの初期化を禁止
    
    ///触覚フィールドバックを発生させるメソッド
    ///Parameter Style: 振動の強さ
    func playImpact(style: UIImpactFeedbackGenerator.FeedbackStyle = .light){
        let generator = UIImpactFeedbackGenerator(style: style)
        //システムに準備をされて遅延をなくす
        generator.prepare()
        generator.impactOccurred()
    }
}
