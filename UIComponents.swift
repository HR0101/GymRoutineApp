//
//  UIComponents.swift
//  GymRoutine
//
//  Created by 原　颯登 on 2025/11/30.
//

import SwiftUI

// MARK: - デザイン拡張 (Theme Colors)
extension Color {
    // init(hex:) は Models.swift に定義済みのため削除
    
    // アプリテーマ色
    static let darkBackground = Color(hex: "121212")
    static let cardBackground = Color(hex: "1E1E1E")
    static let accentGradientStart = Color(hex: "00C6FF")
    static let accentGradientEnd = Color(hex: "0072FF")
}

// MARK: - 共通コンポーネント: ネオンカード
struct NeonCard<Content: View>: View {
    var bodyPart: BodyPart? = nil
    var content: Content
    
    init(bodyPart: BodyPart? = nil, @ViewBuilder content: () -> Content) {
        self.bodyPart = bodyPart
        self.content = content()
    }
    
    var body: some View {
        content
            .background(Color.cardBackground)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [
                                (bodyPart?.color ?? .gray).opacity(0.6),
                                (bodyPart?.color ?? .gray).opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }
}

// MARK: - 共通コンポーネント: 円形プログレス
struct CircularProgressView: View {
    let progress: Double
    let total: Int
    let completed: Int
    var color: Color = .blue
    
    var body: some View {
        ZStack {
            // 背景リング
            Circle()
                .stroke(lineWidth: 12)
                .opacity(0.2)
                .foregroundColor(color)
            
            // 進捗リング
            Circle()
                .trim(from: 0.0, to: CGFloat(min(progress, 1.0)))
                .stroke(style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round))
                .foregroundColor(color)
                .rotationEffect(Angle(degrees: 270.0))
                .animation(.linear, value: progress)
            
            VStack {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.gray)
                Text("\(completed)/\(total)")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - 新機能: インターバルタイマー (Floating)
struct FloatingTimerView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        if viewModel.showTimer {
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    
                    VStack(spacing: 8) {
                        // 時間表示
                        Text(viewModel.timeString(time: viewModel.timeRemaining))
                            .font(.system(size: 24, weight: .bold).monospacedDigit())
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.8))
                            .cornerRadius(12)
                        
                        HStack(spacing: 16) {
                            // +30秒ボタン
                            Button(action: { viewModel.addTime(30) }) {
                                Text("+30s")
                                    .font(.caption).bold()
                                    .padding(8)
                                    .background(Color.gray.opacity(0.3))
                                    .clipShape(Capsule())
                            }
                            
                            // 再生/停止
                            Button(action: { viewModel.toggleTimer() }) {
                                Image(systemName: viewModel.isTimerRunning ? "pause.fill" : "play.fill")
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(Color.accentColor)
                                    .foregroundColor(.white)
                                    .clipShape(Circle())
                            }
                            
                            // 閉じる
                            Button(action: { viewModel.stopTimer() }) {
                                Image(systemName: "xmark")
                                    .font(.title3)
                                    .frame(width: 36, height: 36)
                                    .background(Color.red.opacity(0.8))
                                    .foregroundColor(.white)
                                    .clipShape(Circle())
                            }
                        }
                    }
                    .padding()
                    .background(Material.ultraThinMaterial)
                    .cornerRadius(20)
                    .shadow(radius: 10)
                    .padding(.bottom, 60) // タブバーの上
                    .padding(.trailing, 16)
                }
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        } else {
            // タイマー起動ボタン
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: { viewModel.startTimer(duration: 90) }) { // デフォルト90秒
                        Image(systemName: "timer")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(Color.accentColor)
                            .clipShape(Circle())
                            .shadow(color: .accentColor.opacity(0.5), radius: 8, x: 0, y: 4)
                    }
                    .padding(.bottom, 70)
                    .padding(.trailing, 20)
                }
            }
        }
    }
}

// MARK: - 新しいモダンなカードデザイン (タップ領域修正版)
struct ModernExerciseCardView: View {
    let exercise: Exercise
    let isCompleted: Bool
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 0) {
            // 左側：画像エリア
            ZStack {
                if exercise.hasLocalImage {
                    Image(exercise.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else if let urlStr = exercise.imageURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { ph in
                        if let img = ph.image {
                            img.resizable().aspectRatio(contentMode: .fill)
                        } else {
                            Color.gray.opacity(0.3)
                        }
                    }
                } else {
                    ZStack {
                        Color.black
                        Image(systemName: exercise.part.iconName)
                            .font(.largeTitle)
                            .foregroundColor(exercise.part.color)
                    }
                }
                
                // グラデーションオーバーレイ
                LinearGradient(
                    colors: [.black.opacity(0.6), .clear],
                    startPoint: .bottom,
                    endPoint: .top
                )
            }
            .frame(width: 100, height: 100)
            .clipped()
            
            // 右側：情報エリア
            ZStack {
                // 背景
                Color.cardBackground.opacity(0.95)
                
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        // 部位タグ
                        Text(exercise.part.rawValue)
                            .font(.caption2).bold()
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(exercise.part.color.opacity(0.2))
                                    .overlay(Capsule().stroke(exercise.part.color, lineWidth: 1))
                            )
                            .foregroundColor(exercise.part.color)
                        
                        Text(exercise.name)
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        Text(exercise.equipment)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                    Spacer()
                    
                    // チェックボタン (タップ領域拡大)
                    Button(action: onToggle) {
                        ZStack {
                            // ヒットエリアを広げるための透明な背景
                            Color.black.opacity(0.001)
                                .frame(width: 50, height: 50)
                            
                            Circle()
                                .stroke(isCompleted ? exercise.part.color : Color.gray.opacity(0.5), lineWidth: 2)
                                .frame(width: 36, height: 36)
                            
                            if isCompleted {
                                Circle()
                                    .fill(exercise.part.color)
                                    .frame(width: 24, height: 24)
                                    .shadow(color: exercise.part.color.opacity(0.6), radius: 8, x: 0, y: 0)
                                Image(systemName: "checkmark")
                                    .font(.caption).bold()
                                    .foregroundColor(.black)
                            }
                        }
                    }
                    .buttonStyle(PlainButtonStyle()) // リスト内での誤タップ防止
                    .contentShape(Rectangle()) // 透明部分も含めてタップ可能にする
                }
                .padding(.horizontal, 12)
            }
        }
        .frame(height: 100)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .opacity(isCompleted ? 0.6 : 1.0)
        .animation(.spring(), value: isCompleted)
        .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}
