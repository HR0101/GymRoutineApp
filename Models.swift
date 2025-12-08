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
    
    // MARK: - 1. ユーザー指定のベース種目 (Default Menu)
    static let baseExercises: [Exercise] = [
        // --- 背中 (ご指定の内容) ---
        Exercise(part: .back, name: "DYロー", equipment: "マシン", targetPart: "広背筋・僧帽筋", imageName: "img_back_dy_row", imageURL: nil, description: "胸をパッドに当て、肘を後ろへ強く引きます。背中の厚みを作ります。"),
        Exercise(part: .back, name: "ラットプルダウン", equipment: "マシン", targetPart: "広背筋", imageName: "img_back_lat_pulldown", imageURL: nil, description: "バーを鎖骨に向かって引きます。背中を広くする重要種目です。"),
        Exercise(part: .back, name: "ローイングマシン", equipment: "マシン/ケーブル", targetPart: "広背筋", imageName: "", imageURL: "https://www.hos-minamisenri.com/fitness/wp-content/uploads/2016/06/machine11.jpg", description: "座った状態でグリップを腹部へ引きます。"),

        // --- 腹筋 ---
        Exercise(part: .abs, name: "レッグレイズ", equipment: "自重・台", targetPart: "腹直筋下部", imageName: "img_abs_leg_raise", imageURL: nil, description: "反動を使わず、骨盤を丸め込むように脚を持ち上げます。"),
        Exercise(part: .abs, name: "膝つきレッグレイズ", equipment: "自重・台", targetPart: "腹直筋", imageName: "img_abs_captain_chair", imageURL: nil, description: "肘で体を支え、膝を曲げた状態で引き上げます（ニーレイズ）。腰への負担が少ない種目です。"),

        // --- 肩 ---
        Exercise(part: .shoulder, name: "バックプレス", equipment: "バーベル・スミスマシン", targetPart: "三角筋全体", imageName: "img_shoulder_back_press", imageURL: nil, description: "首の後ろにバーを下ろします。肩の可動域に注意して行いましょう。"),
        Exercise(part: .shoulder, name: "ショルダープレスマシン", equipment: "マシン", targetPart: "三角筋前・中部", imageName: "img_shoulder_press_machine", imageURL: nil, description: "軌道が安定しているため、安全に高重量を扱えます。"),
        Exercise(part: .shoulder, name: "サイドレイズ", equipment: "ダンベル", targetPart: "三角筋中部", imageName: "img_shoulder_side_raise", imageURL: nil, description: "反動を使わず、肘から引き上げるイメージで横に開きます。"),
        Exercise(part: .shoulder, name: "リアデルトイド", equipment: "マシン", targetPart: "三角筋後部", imageName: "img_shoulder_rear_fly", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "パッドに胸を当て、腕を後ろへ大きく開いて肩の後ろ側を鍛えます。"),

        // --- 脚 ---
        Exercise(part: .legs, name: "ダンベルスクワット", equipment: "ダンベル", targetPart: "脚全体", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "ダンベルを両手に持つか、胸の前で抱えてスクワットを行います。"),
        Exercise(part: .legs, name: "レッグプレス", equipment: "マシン", targetPart: "脚全体", imageName: "img_leg_press", imageURL: nil, description: "背中をシートに密着させ、足裏全体でプレートを押し出します。"),

        // --- 腕 ---
        Exercise(part: .arms, name: "インクラインダンベルカール", equipment: "ダンベル・インクラインベンチ", targetPart: "上腕二頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80", description: "傾斜をつけたベンチでカールを行い、二頭筋をストレッチさせます。"),
        Exercise(part: .arms, name: "スカルクラッシャー", equipment: "バーベル/ダンベル", targetPart: "上腕三頭筋", imageName: "img_arm_skull_crusher", imageURL: nil, description: "仰向けになり、額のあたりへウェイトを下ろして伸ばします。"),
        Exercise(part: .arms, name: "ケーブルカール", equipment: "ケーブルマシン", targetPart: "上腕二頭筋", imageName: "img_arm_cable_curl", imageURL: nil, description: "ケーブルの張力を利用し、動作中常に負荷をかけ続けます。"),
        Exercise(part: .arms, name: "ケーブルプレスダウン", equipment: "ケーブルマシン", targetPart: "上腕三頭筋", imageName: "img_arm_push_down", imageURL: nil, description: "肘を固定し、バーを押し下げて三頭筋を収縮させます。"),

        // --- 胸 ---
        Exercise(part: .chest, name: "ベンチプレス", equipment: "バーベル・ラック", targetPart: "大胸筋", imageName: "img_chest_bench_press", imageURL: nil, description: "胸の基本種目。肩甲骨を寄せ、胸を張って動作します。"),
        Exercise(part: .chest, name: "ペクトラルフライ", equipment: "マシン", targetPart: "大胸筋内側", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "腕を閉じる動作で胸を収縮させます。"),
        Exercise(part: .chest, name: "インクラインスミス", equipment: "スミスマシン", targetPart: "大胸筋上部", imageName: "img_chest_incline_smith", imageURL: nil, description: "斜めのベンチで行い、鎖骨付近にバーを下ろして上部を狙います。"),
        Exercise(part: .chest, name: "チェストプレス", equipment: "マシン", targetPart: "大胸筋", imageName: "img_chest_press_machine", imageURL: nil, description: "マシンを使って安全に胸を追い込みます。")
    ]
    
    // MARK: - 2. その他のライブラリ種目 (ダンベル種目を中心に拡充)
    static let otherExercises: [Exercise] = [
        // --- 腕 (ダンベル・バリエーション) ---
        Exercise(part: .arms, name: "ハンマーカール", equipment: "ダンベル", targetPart: "上腕筋・腕橈骨筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80", description: "手のひらを内側に向けた状態でダンベルを持ち上げます。前腕と力こぶの外側を鍛えます。"),
        Exercise(part: .arms, name: "リバースカール", equipment: "EZバー/ダンベル", targetPart: "前腕・上腕筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80", description: "手の甲を上に向けてバーを持ち上げます。前腕を太くするのに効果的です。"),
        Exercise(part: .arms, name: "コンセントレーションカール", equipment: "ダンベル", targetPart: "上腕二頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1583454110551-21f2fa2afe61?w=400&q=80", description: "座って太ももの内側に肘を固定し、集中してカールを行います。"),
        Exercise(part: .arms, name: "ダンベルキックバック", equipment: "ダンベル", targetPart: "上腕三頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "前傾姿勢になり、肘を固定して腕を後ろに伸ばします。二の腕の引き締めに最適です。"),
        Exercise(part: .arms, name: "フレンチプレス", equipment: "ダンベル(両手)", targetPart: "上腕三頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "頭の後ろでダンベルを上下させます。三頭筋の長頭を強くストレッチできます。"),
        Exercise(part: .arms, name: "バーベルカール", equipment: "バーベル", targetPart: "上腕二頭筋", imageName: "img_arm_barbell_curl", imageURL: nil, description: "高重量を扱える二頭筋の基本種目です。"),
        Exercise(part: .arms, name: "ディップス", equipment: "自重/アシスト", targetPart: "上腕三頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1598971639058-211a74a96aea?w=400&q=80", description: "体を押し上げ、二の腕と胸下部を鍛えます。"),

        // --- 肩 (ダンベル・バリエーション) ---
        Exercise(part: .shoulder, name: "ダンベルフロントレイズ", equipment: "ダンベル", targetPart: "三角筋前部", imageName: "", imageURL: "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80", description: "ダンベルを体の前に向かって持ち上げます。"),
        Exercise(part: .shoulder, name: "アーノルドプレス", equipment: "ダンベル", targetPart: "三角筋前・中部", imageName: "", imageURL: "https://images.unsplash.com/photo-1581009146145-b5ef050c2e1e?w=400&q=80", description: "手のひらを自分に向けた状態から、回転させながら押し上げます。"),
        Exercise(part: .shoulder, name: "ダンベルアップライトロウ", equipment: "ダンベル", targetPart: "三角筋・僧帽筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "ダンベルを体の近くを通るようにして顎の下まで引き上げます。"),
        Exercise(part: .shoulder, name: "ダンベルシュラッグ", equipment: "ダンベル", targetPart: "僧帽筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534438327276-14e5300c3a48?w=400&q=80", description: "肩をすくめる動作で首の付け根（僧帽筋）を鍛えます。"),

        // --- 胸 (ダンベル・バリエーション) ---
        Exercise(part: .chest, name: "ダンベルプレス", equipment: "ダンベル・ベンチ", targetPart: "大胸筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "ダンベルを使うことで可動域を広くとれます。"),
        Exercise(part: .chest, name: "ダンベルフライ", equipment: "ダンベル・ベンチ", targetPart: "大胸筋内側", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "ストレッチ種目として非常に効果的です。"),
        Exercise(part: .chest, name: "デクラインダンベルプレス", equipment: "デクラインベンチ", targetPart: "大胸筋下部", imageName: "", imageURL: "https://images.unsplash.com/photo-1534367610401-9f5ed68180aa?w=400&q=80", description: "頭側を低くしたベンチでプレスを行い、胸の下部を強調します。"),
        Exercise(part: .chest, name: "ダンベルプルオーバー", equipment: "ダンベル・ベンチ", targetPart: "大胸筋・広背筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1534367610401-9f5ed68180aa?w=400&q=80", description: "ベンチに仰向けになり、ダンベルを頭の後ろへ下ろします。胸郭を広げる効果があります。"),

        // --- 背中 (ダンベル・バリエーション) ---
        Exercise(part: .back, name: "ワンハンドローイング", equipment: "ダンベル・ベンチ", targetPart: "広背筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1598532163257-ae3c6b2524b6?w=400&q=80", description: "片手と片膝をベンチにつき、ダンベルを引き上げます。"),
        Exercise(part: .back, name: "ダンベルデッドリフト", equipment: "ダンベル", targetPart: "脊柱起立筋・ハム", imageName: "", imageURL: "https://images.unsplash.com/photo-1598532163257-ae3c6b2524b6?w=400&q=80", description: "ダンベルを持って床から立ち上がります。腰への負担がバーベルより調整しやすいです。"),
        Exercise(part: .back, name: "ラックプル", equipment: "パワーラック", targetPart: "背中全体", imageName: "img_back_rack_pull", imageURL: nil, description: "膝の高さからバーベルを持ち上げます。"),
        Exercise(part: .back, name: "チンニング（懸垂）", equipment: "自重/アシスト", targetPart: "背中全体", imageName: "", imageURL: "https://images.unsplash.com/photo-1598971639058-211a74a96aea?w=400&q=80", description: "背中の基本種目。広背筋を大きくストレッチさせます。"),

        // --- 脚 (ダンベル・バリエーション) ---
        Exercise(part: .legs, name: "ダンベルランジ", equipment: "ダンベル", targetPart: "大臀筋・大腿四頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1574680096145-d05b474e2155?w=400&q=80", description: "ダンベルを持ち、片足を大きく前に踏み込みます。"),
        Exercise(part: .legs, name: "ダンベルRDL", equipment: "ダンベル", targetPart: "ハムストリングス", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "膝を軽く曲げたまま上体を倒し、裏ももをストレッチさせます（ルーマニアンデッドリフト）。"),
        Exercise(part: .legs, name: "ダンベルカーフレイズ", equipment: "ダンベル", targetPart: "下腿三頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "ダンベルを持ち、つま先立ち動作を行います。ふくらはぎを鍛えます。"),
        Exercise(part: .legs, name: "ゴブレットスクワット", equipment: "ダンベル", targetPart: "大腿四頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "ダンベルを胸の前で抱えて深くしゃがみます。"),
        Exercise(part: .legs, name: "バーベルスクワット", equipment: "パワーラック", targetPart: "脚全体", imageName: "img_leg_squat", imageURL: nil, description: "BIG3の一つ。下半身全体の筋力アップに不可欠です。"),
        Exercise(part: .legs, name: "レッグエクステンション", equipment: "マシン", targetPart: "大腿四頭筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1579758629938-03607ccdbaba?w=400&q=80", description: "膝を伸ばす動作で太ももの前側を鍛えます。"),
        Exercise(part: .legs, name: "レッグカール", equipment: "マシン", targetPart: "ハムストリングス", imageName: "", imageURL: "https://images.unsplash.com/photo-1576678927484-cc907957088c?w=400&q=80", description: "膝を曲げる動作で太ももの裏側を鍛えます。"),

        // --- 腹筋 (ダンベル・バリエーション) ---
        Exercise(part: .abs, name: "ダンベルサイドベント", equipment: "ダンベル", targetPart: "腹斜筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1571019614242-c5c5dee9f50b?w=400&q=80", description: "片手にダンベルを持ち、体を横に倒してから戻します。くびれ作りに。"),
        Exercise(part: .abs, name: "アブドミナル", equipment: "マシン", targetPart: "腹直筋", imageName: "", imageURL: "https://images.unsplash.com/photo-1517836357463-d25dfeac3438?w=400&q=80", description: "マシンを使って負荷をかけながら腹筋を収縮させます。"),
        
        // --- その他 ---
        Exercise(part: .other, name: "ケトルベルスイング", equipment: "ケトルベル", targetPart: "全身", imageName: "", imageURL: "https://images.unsplash.com/photo-1517963879466-e825c2cbd39b?w=400&q=80", description: "瞬発力と体幹を鍛える全身運動です。")
    ]
    
    // 全ての種目
    static var allExercises: [Exercise] { baseExercises + otherExercises }
    
    static func getDefaultExercises(for parts: [BodyPart]) -> [Exercise] {
        let sortedParts = parts.sorted { p1, p2 in
            let i1 = BodyPart.allCases.firstIndex(of: p1) ?? 0
            let i2 = BodyPart.allCases.firstIndex(of: p2) ?? 0
            return i1 < i2
        }
        var result: [Exercise] = []
        let candidateExercises = baseExercises
        
        for part in sortedParts {
            result.append(contentsOf: candidateExercises.filter { $0.part == part })
        }
        return result
    }
}
