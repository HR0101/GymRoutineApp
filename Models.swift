//
//  Models.swift
//  GymRoutine
//
//  Created by 原　颯登 on 2025/11/29.
//

import Foundation
import SwiftUI

// MARK: - Color Hex Initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - 部位（BodyPart）
enum BodyPart: String, CaseIterable, Codable, Identifiable {
    case chest = "胸"
    case back = "背中"
    case shoulder = "肩"
    case legs = "脚"
    case arms = "腕"
    case abs = "腹筋"
    case other = "その他"
    
    var id: String { self.rawValue }
    
    // 目標種目数
    var targetCount: Int {
        switch self {
        case .chest, .back: return 3
        case .legs: return 2
        case .arms, .shoulder: return 4
        case .abs: return 2
        case .other: return 0
        }
    }
    
    // テーマカラー（ネオン系）
    var color: Color {
        switch self {
        case .chest: return Color(hex: "00FF94") // Neon Green
        case .back: return Color(hex: "00F0FF")  // Cyan
        case .shoulder: return Color(hex: "FF3B30") // Neon Red
        case .legs: return Color(hex: "5E5CE6")  // Indigo
        case .arms: return Color(hex: "BF5AF2")  // Purple
        case .abs: return Color(hex: "FF9F0A")   // Orange
        case .other: return Color.gray
        }
    }
    
    var iconName: String {
        switch self {
        case .chest: return "figure.strengthtraining.traditional"
        case .back: return "figure.rower"
        case .shoulder: return "figure.mind.and.body"
        case .legs: return "figure.run"
        case .arms: return "dumbbell.fill"
        case .abs: return "figure.core.training"
        case .other: return "figure.cross.training"
        }
    }
}

// MARK: - 種目（Exercise）
struct Exercise: Identifiable, Codable, Hashable {
    var id: String { name }
    let part: BodyPart
    let name: String
    let equipment: String
    let targetPart: String
    let imageName: String
    let imageURL: String?
    let description: String
    
    var hasLocalImage: Bool { !imageName.isEmpty }
}

// MARK: - トレーニング実績（WorkoutRecord）
struct WorkoutRecord: Codable, Identifiable {
    var id: String { dateString }
    let dateString: String // "yyyy-MM-dd"
    let completedParts: Set<BodyPart> // その日クリアした部位
    
    var date: Date {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: dateString) ?? Date()
    }
}

// MARK: - データソース (WorkoutData)
struct WorkoutData {
    // 基本種目（Assets画像）
    static let basicExercises: [Exercise] = [
        Exercise(part: .chest, name: "ベンチプレス", equipment: "パワーラック", targetPart: "大胸筋", imageName: "img_chest_bench_press", imageURL: nil, description: "肩甲骨を寄せ，胸を張った状態でバーを胸の上に下ろして押し上げます．"),
        Exercise(part: .chest, name: "インクライン・スミス", equipment: "スミスマシン（斜め）", targetPart: "大胸筋上部", imageName: "img_chest_incline_smith", imageURL: nil, description: "ベンチを斜めにし，鎖骨のあたりへバーを下ろします．"),
        Exercise(part: .chest, name: "チェストプレス", equipment: "チェストプレスマシン", targetPart: "大胸筋", imageName: "img_chest_press_machine", imageURL: nil, description: "マシンを使って安全に胸を追い込みます．"),
        
        Exercise(part: .back, name: "ラックプル", equipment: "パワーラック", targetPart: "背中全体", imageName: "img_back_rack_pull", imageURL: nil, description: "膝の高さからバーベルを持ち上げます．ハーフデッドリフトとも呼ばれます．"),
        Exercise(part: .back, name: "DYロー", equipment: "アイソラテラル DYロー", targetPart: "背中（厚み）", imageName: "img_back_dy_row", imageURL: nil, description: "胸をパッドに当て，肘を後ろへ強く引きます．背中の厚みを作る最強のマシンです．"),
        Exercise(part: .back, name: "ラットプルダウン", equipment: "ラットプルダウン", targetPart: "背中（広がり）", imageName: "img_back_lat_pulldown", imageURL: nil, description: "バーを鎖骨に向かって引きます．背中を広くする重要種目です．"),
        
        Exercise(part: .shoulder, name: "バックプレス", equipment: "スミスマシン（垂直）", targetPart: "三角筋全体", imageName: "img_shoulder_back_press", imageURL: nil, description: "耳の下あたりまでバーを下ろし，真上に押し上げます．"),
        Exercise(part: .shoulder, name: "ショルダープレス", equipment: "ショルダープレスマシン", targetPart: "三角筋前・中部", imageName: "img_shoulder_press_machine", imageURL: nil, description: "背もたれにしっかり背中をつけ，頭上へ押し上げます．"),
        Exercise(part: .shoulder, name: "サイドレイズ", equipment: "ダンベル", targetPart: "三角筋中部", imageName: "img_shoulder_side_raise", imageURL: nil, description: "肘を軽く曲げ，小指側から引き上げるイメージで横に開きます．"),
        Exercise(part: .shoulder, name: "リアデルトフライ", equipment: "ペクトラルフライ/リアデルトイド", targetPart: "三角筋後部", imageName: "img_shoulder_rear_fly", imageURL: nil, description: "パッドに胸を当て，腕を後ろへ大きく開きます．"),
        
        Exercise(part: .legs, name: "バーベルスクワット", equipment: "パワーラック", targetPart: "脚全体", imageName: "img_leg_squat", imageURL: nil, description: "太ももが地面と平行になるまで深くしゃがみます．膝がつま先より出過ぎないよう注意．"),
        Exercise(part: .legs, name: "レッグプレス", equipment: "リニアレッグプレス", targetPart: "脚全体", imageName: "img_leg_press", imageURL: nil, description: "足裏全体でプレートを押し出します．高重量を扱える種目です．"),
        
        Exercise(part: .arms, name: "バーベルカール", equipment: "バーベル", targetPart: "上腕二頭筋", imageName: "img_arm_barbell_curl", imageURL: nil, description: "肘の位置を固定し，力こぶを作るようにバーを巻き上げます．"),
        Exercise(part: .arms, name: "スカルクラッシャー", equipment: "ダンベル＋ベンチ", targetPart: "上腕三頭筋", imageName: "img_arm_skull_crusher", imageURL: nil, description: "仰向けの状態で，おでこの横へダンベルを下ろしてから伸ばします．"),
        Exercise(part: .arms, name: "ケーブルカール", equipment: "ケーブルマシン", targetPart: "上腕二頭筋", imageName: "img_arm_cable_curl", imageURL: nil, description: "負荷が抜けにくい種目です．ゆっくりと下ろすことを意識しましょう．"),
        Exercise(part: .arms, name: "プレスダウン", equipment: "ケーブルマシン", targetPart: "上腕三頭筋", imageName: "img_arm_push_down", imageURL: nil, description: "脇を締め，肘を体側に固定したままバーを押し下げます．"),
        
        Exercise(part: .abs, name: "レッグレイズ", equipment: "パワーラック（ぶら下がり）", targetPart: "腹直筋下部", imageName: "img_abs_leg_raise", imageURL: nil, description: "反動を使わず，骨盤を丸め込むように脚を持ち上げます．"),
        Exercise(part: .abs, name: "肘つきレッグレイズ", equipment: "アシストディップ＆チン", targetPart: "腹直筋下部", imageName: "img_abs_captain_chair", imageURL: nil, description: "肘で体を固定して行います．通常のレッグレイズより腹筋に集中しやすい種目です．")
    ]
    
    // ダンベル & ベンチ種目
    static let dumbbellExercises: [Exercise] = [
        // --- 胸 ---
        Exercise(part: .chest, name: "ダンベルプレス", equipment: "ダンベル・ベンチ", targetPart: "大胸筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "ベンチに仰向けになり，ダンベルを押し上げます．バーベルより可動域を広く取れます．"),
        Exercise(part: .chest, name: "ダンベルフライ", equipment: "ダンベル・ベンチ", targetPart: "大胸筋内側", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "肘を少し曲げた状態で，腕を大きく開いて胸をストレッチさせます．"),
        
        // --- 背中 ---
        Exercise(part: .back, name: "ワンハンドローイング", equipment: "ダンベル・ベンチ", targetPart: "広背筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1598532163257-ae3c6b2524b6?w=400&q=80", description: "片手と片膝をベンチにつき，ダンベルを骨盤の方へ引き上げます．"),
        Exercise(part: .back, name: "ダンベルプルオーバー", equipment: "ダンベル・ベンチ", targetPart: "広背筋・大胸筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534367610401-9f5ed68180aa?w=400&q=80", description: "仰向けの状態で，ダンベルを頭の後ろへ下ろしていきます．縦のストレッチに効果的．"),

        // --- 肩 ---
        Exercise(part: .shoulder, name: "シーテッドダンベルプレス", equipment: "ダンベル・ベンチ(背もたれ)", targetPart: "三角筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80", description: "座った状態でダンベルを頭上へ押し上げます．反動を使わずに肩に集中できます．"),
        Exercise(part: .shoulder, name: "アーノルドプレス", equipment: "ダンベル・ベンチ", targetPart: "三角筋前・中部", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "手のひらを自分に向けた状態から，回転させながら押し上げます．"),

        // --- 腕 ---
        Exercise(part: .arms, name: "インクラインカール", equipment: "ダンベル・ベンチ(斜め)", targetPart: "上腕二頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80", description: "背もたれを斜めにしてカールを行います．腕が後ろに残るためストレッチがかかります．"),
        Exercise(part: .arms, name: "フレンチプレス", equipment: "ダンベル・ベンチ", targetPart: "上腕三頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "頭の後ろでダンベルを上下させます．二の腕の引き締めに最適．"),

        // --- 脚 ---
        Exercise(part: .legs, name: "ブルガリアンスクワット", equipment: "ダンベル・ベンチ", targetPart: "大臀筋・ハム", imageName: "", imageURL: "https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=400&q=80", description: "片足をベンチに乗せて行うスクワット．ヒップアップに非常に効果的です．"),
        Exercise(part: .legs, name: "ゴブレットスクワット", equipment: "ダンベル", targetPart: "大腿四頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "ダンベルを胸の前で抱えて深くしゃがみます．フォームが安定しやすい種目．")
    ]
    
    // マシン種目 (Web Images)
    static let machineExercises: [Exercise] = [
        // --- 胸 ---
        Exercise(part: .chest, name: "ペクトラルフライ", equipment: "ペクトラルフライ", targetPart: "大胸筋内側", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "腕を閉じる動作で胸の内側を鍛えます．"),
        Exercise(part: .chest, name: "アイソラテラル インクラインプレス", equipment: "プレートロード", targetPart: "大胸筋上部", imageName: "", imageURL: "https://images.unsplash.com/photo-1534367507873-d2d7e24c797f?w=400&q=80", description: "左右独立して動くマシンで，上部を狙います．"),
        Exercise(part: .chest, name: "アイソラテラル デクラインプレス", equipment: "プレートロード", targetPart: "大胸筋下部", imageName: "", imageURL: "https://images.unsplash.com/photo-1534367610401-9f5ed68180aa?w=400&q=80", description: "下の方向へ押し出し，胸の下部を鍛えます．"),
        // --- 背中 ---
        Exercise(part: .back, name: "ロー（マシンロー）", equipment: "ローイングマシン", targetPart: "広背筋・僧帽筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1598532163257-ae3c6b2524b6?w=400&q=80", description: "座った状態でグリップを腹部へ引きます．"),
        Exercise(part: .back, name: "アイソラテラル ワイドプルダウン", equipment: "プレートロード", targetPart: "広背筋外側", imageName: "", imageURL: "https://images.unsplash.com/photo-1605296867304-6f25348061fc?w=400&q=80", description: "ワイドグリップで引き下ろし，背中の広がりを作ります．"),
        Exercise(part: .back, name: "チンニング（懸垂）", equipment: "アシストディップ＆チン", targetPart: "背中全体", imageName: "", imageURL: "https://images.unsplash.com/photo-1598971639058-211a74a96aea?w=400&q=80", description: "自重またはアシスト付きで懸垂を行います．"),
        Exercise(part: .back, name: "バックエクステンション", equipment: "バックエクステンションベンチ", targetPart: "脊柱起立筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1532029837066-6e40397e1c82?w=400&q=80", description: "腰背部を鍛えます．反りすぎに注意．"),
        // --- 肩 ---
        Exercise(part: .shoulder, name: "リアデルトイド", equipment: "リアデルトイドマシン", targetPart: "三角筋後部", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "腕を後ろに開き，肩の後ろ側を鍛えます．"),
        // --- 脚 ---
        Exercise(part: .legs, name: "シーテッドレッグプレス", equipment: "レッグプレスマシン", targetPart: "脚全体", imageName: "", imageURL: "https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=400&q=80", description: "座った姿勢でウエイトスタックを押し出します．"),
        Exercise(part: .legs, name: "レッグエクステンション", equipment: "レッグエクステンション", targetPart: "大腿四頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "膝を伸ばす動作で太ももの前側を鍛えます．"),
        Exercise(part: .legs, name: "レッグカール", equipment: "レッグカールマシン", targetPart: "ハムストリングス", imageName: "", imageURL: "https://images.unsplash.com/photo-1576678927484-cc907957088c?w=400&q=80", description: "膝を曲げる動作で太ももの裏側を鍛えます．"),
        // --- 腕 ---
        Exercise(part: .arms, name: "バイセップスカール（マシン）", equipment: "カールマシン", targetPart: "上腕二頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80", description: "マシンを使って肘を曲げます．"),
        Exercise(part: .arms, name: "シーテッドアームカール", equipment: "プリチャーカールマシン", targetPart: "上腕二頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80", description: "肘をパッドに固定してカールを行います．"),
        Exercise(part: .arms, name: "ディップス", equipment: "アシストディップ＆チン", targetPart: "上腕三頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1598971639058-211a74a96aea?w=400&q=80", description: "体を押し上げ，二の腕と胸下部を鍛えます．"),
        // --- 腹筋 ---
        Exercise(part: .abs, name: "アブドミナル", equipment: "アブドミナルマシン", targetPart: "腹直筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400&q=80", description: "上体を丸め込み，腹筋を収縮させます．"),
        Exercise(part: .abs, name: "トーソローテーション", equipment: "ロータリートルソー", targetPart: "腹斜筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "体幹を捻り，脇腹を鍛えます．"),
        Exercise(part: .abs, name: "デクラインシットアップ", equipment: "デクラインベンチ", targetPart: "腹直筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400&q=80", description: "傾斜のついたベンチで腹筋運動を行います．"),
        // --- その他 ---
        Exercise(part: .other, name: "ダンベル（フリー）", equipment: "ダンベル", targetPart: "全身", imageName: "", imageURL: "https://images.unsplash.com/photo-1586401100295-7a8096fd231a?w=400&q=80", description: "ダンベルを用いた自由な種目．"),
        Exercise(part: .other, name: "ケトルベル", equipment: "ケトルベル", targetPart: "全身", imageName: "", imageURL: "https://images.unsplash.com/photo-1517963879466-e825c2cbd39b?w=400&q=80", description: "スイングなどの全身運動に使用します．")
    ]
    
    // 【重要】全ての種目を結合したリスト
    static var allExercises: [Exercise] { basicExercises + dumbbellExercises + machineExercises }
    
    // 【修正】全ての定義済み種目（基本+ダンベル+マシン）を対象にメニューを生成する
    static func getDefaultExercises(for parts: [BodyPart]) -> [Exercise] {
        let sortedParts = parts.sorted { p1, p2 in
            let i1 = BodyPart.allCases.firstIndex(of: p1) ?? 0
            let i2 = BodyPart.allCases.firstIndex(of: p2) ?? 0
            return i1 < i2
        }
        var result: [Exercise] = []
        
        // ここで必ず `allExercises` を使う（basic + dumbbell + machine）
        let candidateExercises = allExercises
        
        for part in sortedParts {
            result.append(contentsOf: candidateExercises.filter { $0.part == part })
        }
        return result
    }
}
