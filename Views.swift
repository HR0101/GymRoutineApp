//
//  Views.swift
//  GymRoutine
//
//  Created by 原　颯登 on 2025/11/29.
//

import SwiftUI

// MARK: - メイン画面 (TabView)
struct MainTabView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    init(viewModel: WorkoutViewModel) {
        self.viewModel = viewModel
        // TabBarの見た目を黒基調に
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.darkBackground)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        ZStack {
            TabView {
                HomeView(viewModel: viewModel)
                    .tabItem { Label("HOME", systemImage: "house.fill") }
                
                MachineCheckListView(viewModel: viewModel)
                    .tabItem { Label("CHECK", systemImage: "checkmark.circle.fill") }
                
                CalendarView(viewModel: viewModel) // 新機能
                    .tabItem { Label("HISTORY", systemImage: "calendar") }
                
                AllExercisesView(viewModel: viewModel, isSelectionMode: false)
                    .tabItem { Label("LIBRARY", systemImage: "books.vertical.fill") }
            }
            .accentColor(.white)
            
            // 全画面共通：フローティングタイマー
            FloatingTimerView(viewModel: viewModel)
        }
        .preferredColorScheme(.dark) // 強制ダークモード
    }
}

// MARK: - 1. ホーム画面 (HomeView) - デザイン刷新
struct HomeView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var showingSettings = false
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                Color.darkBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // カスタムヘッダー (既存のものを再利用)
                    HomeHeaderView(viewModel: viewModel)
                        .padding(.bottom, 10)
                    
                    let exercises = viewModel.getTodayExercises()
                    
                    if exercises.isEmpty {
                        RestDayView(action: { showingAddSheet = true })
                    } else {
                        // Listを廃止し、より柔軟なデザインのためにScrollView + LazyVStackを採用
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                // 今日の日付セクションタイトル
                                HStack {
                                    Text("TODAY'S MENU")
                                        .font(.caption).bold().tracking(2)
                                        .foregroundColor(.gray)
                                    Spacer()
                                    // 編集モードへの遷移（簡易版）
                                    Button(action: { showingAddSheet = true }) {
                                        Text("編集・追加")
                                            .font(.caption).bold()
                                            .foregroundColor(.accentColor)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.top, 10)
                                
                                ForEach(exercises) { exercise in
                                    // ナビゲーションリンクとカード
                                    NavigationLink(destination: ExerciseDetailView(exercise: exercise)) {
                                        ModernExerciseCardView(
                                            exercise: exercise,
                                            isCompleted: viewModel.isMachineCompleted(exercise.name),
                                            onToggle: {
                                                // バイブレーションとトグル
                                                let generator = UIImpactFeedbackGenerator(style: .medium)
                                                generator.impactOccurred()
                                                viewModel.toggleMachine(exercise.name)
                                            }
                                        )
                                    }
                                    .buttonStyle(PlainButtonStyle()) // NavigationLinkのハイライト消去
                                    .contextMenu {
                                        // 長押しで削除機能を提供（ListのonDeleteの代わり）
                                        Button(role: .destructive) {
                                            deleteExercise(exercise)
                                        } label: {
                                            Label("メニューから削除", systemImage: "trash")
                                        }
                                    }
                                }
                                
                                // 下部の余白（フローティングタイマー用）
                                Color.clear.frame(height: 100)
                            }
                            .padding(.horizontal)
                        }
                    }
                }
            }
            .navigationBarHidden(true) // デフォルトのナビバーを隠してカスタムヘッダーを強調
            .sheet(isPresented: $showingSettings) {
                SettingsView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingAddSheet) {
                NavigationStack {
                    AllExercisesView(viewModel: viewModel, isSelectionMode: true)
                }
            }
            
            // 設定ボタン（ヘッダーの上に配置）
            VStack {
                HStack {
                    Button(action: { showingSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title3)
                            .foregroundColor(.gray)
                            .padding()
                            .background(Color.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                Spacer()
            }
            .padding(.top, 50) // ノッチ回避
            .padding(.leading, 16)
        }
    }
    
    // 削除ロジック
    private func deleteExercise(_ exercise: Exercise) {
        let wd = Calendar.current.component(.weekday, from: Date())
        var currentMenu = viewModel.getTodayExercises()
        if let index = currentMenu.firstIndex(where: { $0.id == exercise.id }) {
            currentMenu.remove(at: index)
            viewModel.updateMenu(for: wd, exercises: currentMenu)
        }
    }
}

// ホームヘッダー
struct HomeHeaderView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // 日付と曜日
            HStack {
                VStack(alignment: .leading) {
                    Text(Date(), format: .dateTime.month().day())
                        .font(.caption).foregroundColor(.gray)
                    Text(Date(), format: .dateTime.weekday(.wide))
                        .font(.title).bold().foregroundColor(.white)
                }
                Spacer()
                // 部位タグ
                let weekday = Calendar.current.component(.weekday, from: Date())
                let parts = viewModel.weeklySchedule[weekday] ?? []
                HStack {
                    ForEach(parts.sorted(by: { $0.rawValue < $1.rawValue })) { part in
                        Text(part.rawValue)
                            .font(.caption).bold()
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(part.color.opacity(0.8))
                            .foregroundColor(.black)
                            .cornerRadius(4)
                    }
                }
            }
            .padding(.horizontal)
            
            // 達成状況 (リングチャート)
            let completedParts = viewModel.completedPartsCount
            let goal = 3
            HStack(spacing: 30) {
                CircularProgressView(progress: Double(completedParts)/Double(goal), total: goal, completed: completedParts, color: .accentColor)
                    .frame(width: 80, height: 80)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("DAILY GOAL").font(.caption).foregroundColor(.gray).tracking(2)
                    if completedParts >= goal {
                        Text("COMPLETE!!").font(.title2).fontWeight(.black).foregroundColor(.green)
                        Text("お疲れ様でした！").font(.caption).foregroundColor(.white)
                    } else {
                        Text("あと \(goal - completedParts) 部位").font(.title2).fontWeight(.black).foregroundColor(.white)
                        Text("3部位達成を目指しましょう").font(.caption).foregroundColor(.gray)
                    }
                }
                Spacer()
            }
            .padding()
            .background(Color.cardBackground)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 5)
            .padding(.horizontal)
        }
        .padding(.bottom, 20)
        .background(Color.darkBackground)
    }
}

// 休憩日ビュー
struct RestDayView: View {
    var action: () -> Void
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "moon.stars.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow.opacity(0.8))
                .shadow(color: .yellow.opacity(0.5), radius: 20)
            
            Text("REST DAY").font(.title).fontWeight(.heavy).foregroundColor(.white).tracking(2)
            Text("今日は予定がありません．\nしっかり休養するか、メニューを作成してください．").multilineTextAlignment(.center).foregroundColor(.gray)
            
            Button(action: action) {
                Text("トレーニングを追加").bold()
                    .padding().frame(width: 200)
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(30)
                    .foregroundColor(.white)
            }
            Spacer()
        }
    }
}

// MARK: - 2. マシンチェック画面 (MachineCheckListView)
struct MachineCheckListView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 24) {
                        ForEach(BodyPart.allCases) { part in
                            if part.targetCount > 0 { // 目標がある部位のみ
                                PartProgressSection(part: part, viewModel: viewModel)
                            }
                        }
                    }
                    .padding()
                    .padding(.bottom, 80) // タイマー分空ける
                }
            }
            .navigationTitle("CHECK LIST")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// 部位ごとのセクション
struct PartProgressSection: View {
    let part: BodyPart
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var isExpanded = true
    
    var body: some View {
        let progress = viewModel.getPartProgress(part: part)
        let isDone = progress >= 1.0
        
        NeonCard(bodyPart: part) {
            VStack(spacing: 0) {
                // ヘッダー
                Button(action: { withAnimation { isExpanded.toggle() } }) {
                    HStack {
                        Image(systemName: part.iconName)
                            .foregroundColor(part.color)
                            .frame(width: 30)
                        
                        Text(part.rawValue).font(.title3).bold().foregroundColor(.white)
                        Spacer()
                        
                        // 進捗バー (ミニ)
                        VStack(alignment: .trailing) {
                            HStack {
                                Text("\(Int(progress * 100))%")
                                    .font(.caption).bold().foregroundColor(isDone ? .green : .gray)
                                if isDone { Image(systemName: "checkmark.seal.fill").foregroundColor(.green) }
                            }
                            ProgressView(value: min(progress, 1.0))
                                .progressViewStyle(LinearProgressViewStyle(tint: isDone ? .green : part.color))
                                .frame(width: 80)
                        }
                        
                        Image(systemName: "chevron.down")
                            .rotationEffect(.degrees(isExpanded ? 0 : -90))
                            .foregroundColor(.gray)
                    }
                    .padding()
                }
                
                // リスト
                if isExpanded {
                    Divider().background(Color.white.opacity(0.1))
                    let exercises = WorkoutData.allExercises.filter { $0.part == part }
                    
                    VStack(spacing: 0) {
                        ForEach(exercises) { exercise in
                            HStack {
                                Text(exercise.name).font(.subheadline).foregroundColor(.white.opacity(0.9))
                                Spacer()
                                CheckButton(isCompleted: viewModel.isMachineCompleted(exercise.name)) {
                                    let generator = UIImpactFeedbackGenerator(style: .light); generator.impactOccurred()
                                    viewModel.toggleMachine(exercise.name)
                                }
                                .scaleEffect(0.8)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 12)
                            
                            if exercise != exercises.last {
                                Divider().background(Color.white.opacity(0.1)).padding(.leading, 16)
                            }
                        }
                    }
                    .padding(.bottom, 8)
                }
            }
        }
    }
}

// MARK: - 3. 実績カレンダー (CalendarView) ※新機能
struct CalendarView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    let columns = Array(repeating: GridItem(.flexible()), count: 7)
    let days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // 今月の統計
                        HStack {
                            StatBox(label: "WORKOUTS", value: "\(viewModel.workoutHistory.count)")
                            StatBox(label: "CURRENT STREAK", value: "3") // ※ロジック未実装のため仮
                        }.padding(.horizontal)
                        
                        // カレンダーグリッド
                        NeonCard {
                            VStack {
                                HStack {
                                    ForEach(days, id: \.self) { day in
                                        Text(day).font(.caption).bold().foregroundColor(.gray).frame(maxWidth: .infinity)
                                    }
                                }.padding(.top)
                                
                                LazyVGrid(columns: columns, spacing: 15) {
                                    // 簡易的に今月の日付を表示 (1~30)
                                    // ※実運用ではCalendarロジックが必要だが、UIデモとして
                                    ForEach(1...30, id: \.self) { day in
                                        let dateStr = String(format: "2024-11-%02d", day) // 仮: 年月は固定
                                        let record = viewModel.workoutHistory.first(where: { $0.dateString == dateStr })
                                        
                                        VStack(spacing: 4) {
                                            Text("\(day)").font(.subheadline).foregroundColor(.white)
                                            // ドット表示
                                            HStack(spacing: 2) {
                                                if let record = record {
                                                    ForEach(Array(record.completedParts).prefix(3)) { part in
                                                        Circle().fill(part.color).frame(width: 4, height: 4)
                                                    }
                                                } else {
                                                    Circle().fill(Color.clear).frame(width: 4, height: 4)
                                                }
                                            }
                                        }
                                        .frame(height: 40)
                                        .background(record != nil ? Color.white.opacity(0.1) : Color.clear)
                                        .cornerRadius(8)
                                    }
                                }.padding()
                            }
                        }.padding()
                        
                        Text("カレンダーは実績に応じてドットが点灯します．\n継続してカレンダーを埋めましょう！")
                            .font(.caption).foregroundColor(.gray).multilineTextAlignment(.center)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("HISTORY")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct StatBox: View {
    let label: String, value: String
    var body: some View {
        VStack {
            Text(value).font(.system(size: 32, weight: .heavy, design: .rounded)).foregroundColor(.white)
            Text(label).font(.caption).bold().foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.cardBackground)
        .cornerRadius(16)
    }
}

// MARK: - 4. ライブラリ (AllExercisesView)
struct AllExercisesView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    let isSelectionMode: Bool
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                List {
                    ForEach(BodyPart.allCases) { part in
                        Section(header: Text(part.rawValue).font(.title3).bold().foregroundColor(part.color)) {
                            let exercises = WorkoutData.allExercises.filter { $0.part == part }
                            ForEach(exercises) { exercise in
                                ZStack {
                                    ExerciseRow(exercise: exercise)
                                    if isSelectionMode {
                                        Button(action: {
                                            viewModel.addExercise(exercise, to: Calendar.current.component(.weekday, from: Date()))
                                            dismiss()
                                        }) { EmptyView() }
                                        HStack { Spacer(); Image(systemName: "plus.circle.fill").font(.title2).foregroundColor(.accentColor) }
                                    } else {
                                        NavigationLink(destination: ExerciseDetailView(exercise: exercise)) { EmptyView() }.opacity(0)
                                    }
                                }
                                .listRowBackground(Color.cardBackground)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle(isSelectionMode ? "種目を選択" : "LIBRARY")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - 共通: カード部品 (ExerciseCard - Legacy)
// ライブラリ画面等でまだ使用する可能性があるため残すが、HomeViewはModern版を使用
struct ExerciseCard: View {
    let exercise: Exercise
    @ObservedObject var viewModel: WorkoutViewModel
    
    var body: some View {
        NeonCard(bodyPart: exercise.part) {
            HStack(spacing: 16) {
                // 画像
                ZStack {
                    if exercise.hasLocalImage {
                        Image(exercise.imageName).resizable().aspectRatio(contentMode: .fill)
                    } else if let urlStr = exercise.imageURL, let url = URL(string: urlStr) {
                        AsyncImage(url: url) { ph in
                            if let img = ph.image { img.resizable().aspectRatio(contentMode: .fill) }
                            else { Color.gray.opacity(0.2) }
                        }
                    } else {
                        Image(systemName: exercise.part.iconName).font(.largeTitle).foregroundColor(exercise.part.color)
                    }
                }
                .frame(width: 80, height: 80).clipped().background(Color.black)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(exercise.name).font(.headline).bold().foregroundColor(.white).lineLimit(1)
                    HStack {
                        Text(exercise.part.rawValue)
                            .font(.caption2).bold()
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(exercise.part.color.opacity(0.8)).foregroundColor(.black).cornerRadius(4)
                        Text(exercise.equipment).font(.caption).foregroundColor(.gray).lineLimit(1)
                    }
                }
                Spacer()
            }
            .frame(height: 80)
            .cornerRadius(16) // 画像の角丸はCardのクリップで
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

struct ExerciseRow: View {
    let exercise: Exercise
    var body: some View {
        HStack {
            Text(exercise.name).foregroundColor(.white)
            Spacer()
            Text(exercise.part.rawValue).font(.caption).foregroundColor(exercise.part.color)
        }
    }
}

// チェックボタン
struct CheckButton: View {
    let isCompleted: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                .resizable()
                .frame(width: 32, height: 32)
                .foregroundColor(isCompleted ? .green : .gray.opacity(0.5))
                .background(Circle().fill(Color.black)) // 背景透過防止
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 5. 設定画面等は既存ロジックを流用し、背景色などを調整
struct SettingsView: View {
    @ObservedObject var viewModel: WorkoutViewModel; @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section { Text("各曜日に行う部位を選択してください．").listRowBackground(Color.cardBackground) }
                ForEach(1...7, id: \.self) { weekday in
                    NavigationLink { DaySettingEditor(viewModel: viewModel, weekday: weekday) } label: {
                        HStack {
                            Text(viewModel.getWeekdayLabel(for: weekday)).bold().frame(width: 50, alignment: .leading).foregroundColor(.white)
                            let parts = viewModel.weeklySchedule[weekday] ?? []
                            if parts.isEmpty { Text("休息日").foregroundColor(.gray) }
                            else { Text(parts.map { $0.rawValue }.joined(separator: "・")).foregroundColor(.accentColor) }
                        }
                    }.listRowBackground(Color.cardBackground)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.darkBackground)
            .navigationTitle("SCHEDULE").toolbar { Button("完了") { dismiss() } }
        }
    }
}

struct ExerciseDetailView: View {
    let exercise: Exercise
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 画像 (大きく)
                    if exercise.hasLocalImage {
                        Image(exercise.imageName).resizable().aspectRatio(contentMode: .fill).frame(height: 250).clipped()
                    } else if let urlStr = exercise.imageURL, let url = URL(string: urlStr) {
                        AsyncImage(url: url) { ph in
                            if let img = ph.image { img.resizable().aspectRatio(contentMode: .fill) }
                            else { ProgressView() }
                        }.frame(height: 250).clipped()
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text(exercise.name).font(.system(size: 32, weight: .heavy)).foregroundColor(.white)
                        HStack {
                            Label(exercise.part.rawValue, systemImage: exercise.part.iconName).foregroundColor(exercise.part.color)
                            Spacer()
                            Label(exercise.equipment, systemImage: "dumbbell.fill").foregroundColor(.gray)
                        }
                        .padding().background(Color.cardBackground).cornerRadius(12)
                        
                        Text("POINT").font(.caption).bold().foregroundColor(.accentColor)
                        Text(exercise.description).font(.body).lineSpacing(8).foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}

struct DaySettingEditor: View {
    @ObservedObject var viewModel: WorkoutViewModel; let weekday: Int
    // プリセット定義は以前と同じ
    private let pairPresets: [(String, Set<BodyPart>)] = [("肩・腹筋", [.shoulder, .abs]), ("脚・腕", [.legs, .arms]), ("胸・背中", [.chest, .back])]
    private let trioPresets: [(String, Set<BodyPart>)] = [("胸・肩・腹筋", [.chest, .shoulder, .abs]), ("脚・腕・背中", [.legs, .arms, .back])]
    
    var body: some View {
        List {
            Section(header: Text("部位を選択")) {
                ForEach(BodyPart.allCases) { part in
                    Button(action: { viewModel.togglePart(part, for: weekday) }) {
                        HStack { Label(part.rawValue, systemImage: part.iconName).foregroundColor(part.color); Spacer(); if viewModel.hasPart(part, on: weekday) { Image(systemName: "checkmark").foregroundColor(.accentColor) } }
                    }
                }
            }
            Section(header: Text("プリセット")) { ForEach(pairPresets + trioPresets, id: \.0) { t, p in PresetButton(title: t, parts: p, viewModel: viewModel, weekday: weekday) } }
        }
        .scrollContentBackground(.hidden).background(Color.darkBackground)
    }
}

struct PresetButton: View {
    let title: String; let parts: Set<BodyPart>; @ObservedObject var viewModel: WorkoutViewModel; let weekday: Int
    var body: some View {
        Button(action: { viewModel.setParts(parts, for: weekday) }) {
            HStack { Text(title).foregroundColor(.white); Spacer(); if viewModel.weeklySchedule[weekday] == parts { Image(systemName: "checkmark.circle.fill").foregroundColor(.accentColor) } }
        }
    }
}
