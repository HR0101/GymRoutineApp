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
                
                CalendarView(viewModel: viewModel)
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

// MARK: - 1. ホーム画面 (HomeView)
struct HomeView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var showingSettings = false
    @State private var showingAddSheet = false
    @State private var isEditing = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // 背景
                Color.darkBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // ヘッダー
                    HomeHeaderView(viewModel: viewModel, onSettingsTap: {
                        showingSettings = true
                    })
                    .padding(.bottom, 10)
                    
                    let exercises = viewModel.getTodayExercises()
                    
                    if exercises.isEmpty {
                        RestDayView(action: { showingAddSheet = true })
                    } else {
                        // コントロールバー
                        HStack {
                            Text("TODAY'S MENU")
                                .font(.caption).bold().tracking(2)
                                .foregroundColor(.gray)
                            Spacer()
                            
                            // 並び替えボタン
                            Button(action: { withAnimation { isEditing.toggle() } }) {
                                HStack(spacing: 4) {
                                    Image(systemName: "arrow.up.arrow.down")
                                    Text(isEditing ? "完了" : "並び替え")
                                }
                                .font(.caption).bold()
                                .foregroundColor(isEditing ? .green : .white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(isEditing ? Color.green.opacity(0.2) : Color.cardBackground)
                                .cornerRadius(8)
                            }
                            
                            // 追加ボタン
                            Button(action: { showingAddSheet = true }) {
                                Image(systemName: "plus")
                                    .font(.caption).bold()
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color.black)
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 4)
                        
                        // メニューリスト
                        List {
                            ForEach(exercises) { exercise in
                                ZStack {
                                    // 詳細画面へViewModelを渡す
                                    NavigationLink(destination: ExerciseDetailView(exercise: exercise, viewModel: viewModel)) {
                                        EmptyView()
                                    }
                                    .opacity(0)
                                    
                                    // カード本体
                                    ModernExerciseCardView(
                                        exercise: exercise,
                                        isCompleted: viewModel.isMachineCompleted(exercise.name),
                                        onToggle: {
                                            let generator = UIImpactFeedbackGenerator(style: .medium)
                                            generator.impactOccurred()
                                            viewModel.toggleMachine(exercise.name)
                                        }
                                    )
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            }
                            .onMove(perform: viewModel.reorderTodayExercises)
                            .onDelete { indexSet in
                                let wd = Calendar.current.component(.weekday, from: Date())
                                var current = exercises
                                current.remove(atOffsets: indexSet)
                                viewModel.updateMenu(for: wd, exercises: current)
                            }
                            
                            // 余白
                            Color.clear.frame(height: 80)
                                .listRowBackground(Color.clear)
                        }
                        .listStyle(.plain)
                        .environment(\.editMode, .constant(isEditing ? .active : .inactive))
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSettings) {
                SettingsView(viewModel: viewModel)
            }
            .sheet(isPresented: $showingAddSheet) {
                NavigationStack {
                    AllExercisesView(viewModel: viewModel, isSelectionMode: true)
                }
            }
        }
    }
}

// ホームヘッダー
struct HomeHeaderView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    var onSettingsTap: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            // 上段
            HStack(alignment: .center, spacing: 16) {
                Button(action: onSettingsTap) {
                    Image(systemName: "gearshape.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .padding(10)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Circle())
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(Date(), format: .dateTime.month().day())
                        .font(.caption).bold().foregroundColor(.gray)
                    Text(Date(), format: .dateTime.weekday(.wide))
                        .font(.title3).bold().foregroundColor(.white)
                }
                
                Spacer()
                
                let weekday = Calendar.current.component(.weekday, from: Date())
                let parts = viewModel.weeklySchedule[weekday] ?? []
                HStack(spacing: 6) {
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
            .padding(.top, 10)
            
            // 下段: 達成状況
            let completedParts = viewModel.completedPartsCount
            let goal = 3
            HStack(spacing: 20) {
                CircularProgressView(progress: Double(completedParts)/Double(goal), total: goal, completed: completedParts, color: .accentColor)
                    .frame(width: 70, height: 70)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("DAILY GOAL").font(.caption).bold().foregroundColor(.gray).tracking(1)
                    if completedParts >= goal {
                        Text("COMPLETE!!").font(.title3).fontWeight(.black).foregroundColor(.green)
                        Text("お疲れ様でした！").font(.caption).foregroundColor(.white)
                    } else {
                        Text("あと \(max(0, goal - completedParts)) 部位").font(.title3).fontWeight(.black).foregroundColor(.white)
                        Text("3部位達成を目指しましょう").font(.caption).foregroundColor(.gray)
                    }
                }
                Spacer()
            }
            .padding(16)
            .background(Color.cardBackground)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
            .padding(.horizontal)
        }
        .padding(.bottom, 10)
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

// MARK: - 2. マシンチェック画面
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
                    .padding(.bottom, 80)
                }
            }
            .navigationTitle("CHECK LIST")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct PartProgressSection: View {
    let part: BodyPart
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var isExpanded = true
    
    var body: some View {
        let progress = viewModel.getPartProgress(part: part)
        let isDone = progress >= 1.0
        
        NeonCard(bodyPart: part) {
            VStack(spacing: 0) {
                Button(action: { withAnimation { isExpanded.toggle() } }) {
                    HStack {
                        Image(systemName: part.iconName)
                            .foregroundColor(part.color)
                            .frame(width: 30)
                        Text(part.rawValue).font(.title3).bold().foregroundColor(.white)
                        Spacer()
                        VStack(alignment: .trailing) {
                            HStack {
                                Text("\(Int(progress * 100))%").font(.caption).bold().foregroundColor(isDone ? .green : .gray)
                                if isDone { Image(systemName: "checkmark.seal.fill").foregroundColor(.green) }
                            }
                            ProgressView(value: min(progress, 1.0))
                                .progressViewStyle(LinearProgressViewStyle(tint: isDone ? .green : part.color))
                                .frame(width: 80)
                        }
                        Image(systemName: "chevron.down").rotationEffect(.degrees(isExpanded ? 0 : -90)).foregroundColor(.gray)
                    }
                    .padding()
                }
                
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

// MARK: - 3. 実績カレンダー (修正版)
struct CalendarView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var currentMonth: Date = Date()
    
    // カレンダー設定
    private let calendar = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    private let days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 20) {
                        // 統計ヘッダー
                        HStack {
                            StatBox(label: "WORKOUTS", value: "\(viewModel.workoutHistory.count)")
                            StatBox(label: "STREAK", value: calculateStreak())
                        }.padding(.horizontal)
                        
                        // カレンダーカード
                        NeonCard {
                            VStack(spacing: 16) {
                                // 月送りヘッダー
                                HStack {
                                    Button(action: { changeMonth(by: -1) }) {
                                        Image(systemName: "chevron.left").padding().foregroundColor(.white)
                                    }
                                    Spacer()
                                    Text(monthTitle(from: currentMonth))
                                        .font(.title3).bold().foregroundColor(.white)
                                    Spacer()
                                    Button(action: { changeMonth(by: 1) }) {
                                        Image(systemName: "chevron.right").padding().foregroundColor(.white)
                                    }
                                }
                                
                                // 曜日ヘッダー
                                HStack {
                                    ForEach(days, id: \.self) { day in
                                        Text(day)
                                            .font(.caption2).bold()
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                                
                                // 日付グリッド
                                LazyVGrid(columns: columns, spacing: 10) {
                                    // 月初めの空白セル
                                    ForEach(0..<firstWeekdayOfMonth(), id: \.self) { _ in
                                        Color.clear.frame(height: 40)
                                    }
                                    
                                    // 日付セル (1日〜月末)
                                    ForEach(daysInMonth(), id: \.self) { date in
                                        let dateStr = dateToString(date)
                                        let record = viewModel.workoutHistory.first(where: { $0.dateString == dateStr })
                                        let isToday = calendar.isDateInToday(date)
                                        
                                        VStack(spacing: 4) {
                                            Text("\(calendar.component(.day, from: date))")
                                                .font(isToday ? .body : .subheadline) // 今日なら少し大きく
                                                .fontWeight(isToday ? .heavy : .regular)
                                                .foregroundColor(isToday ? .accentColor : .white)
                                            
                                            // 実績ドット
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
                                        .frame(maxWidth: .infinity) // タップしやすく
                                        .background(
                                            ZStack {
                                                // 実績ありの背景
                                                if record != nil { Color.white.opacity(0.1) }
                                                // 【修正】今日の場合は背景にも薄く色をつけて目立たせる
                                                if isToday { Color.accentColor.opacity(0.15) }
                                            }
                                        )
                                        .cornerRadius(8)
                                        .overlay(
                                            // 【修正】今日の枠線を太く (1 -> 2)
                                            isToday ? RoundedRectangle(cornerRadius: 8).stroke(Color.accentColor, lineWidth: 2) : nil
                                        )
                                    }
                                }
                            }
                            .padding()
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
    
    // MARK: - Calendar Logic
    
    // 月の変更
    private func changeMonth(by value: Int) {
        if let newDate = calendar.date(byAdding: .month, value: value, to: currentMonth) {
            currentMonth = newDate
        }
    }
    
    // ヘッダー表示用 (ex: 2024年 12月)
    private func monthTitle(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年 M月"
        return formatter.string(from: date)
    }
    
    // 日付 -> 文字列 (記録検索用: yyyy-MM-dd)
    private func dateToString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    // 月初めの曜日オフセット (日=0, 月=1...)
    private func firstWeekdayOfMonth() -> Int {
        let components = calendar.dateComponents([.year, .month], from: currentMonth)
        guard let firstDayOfMonth = calendar.date(from: components) else { return 0 }
        return calendar.component(.weekday, from: firstDayOfMonth) - 1
    }
    
    // その月の日付配列を取得
    private func daysInMonth() -> [Date] {
        guard let range = calendar.range(of: .day, in: .month, for: currentMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: currentMonth))
        else { return [] }
        
        return range.compactMap { day -> Date? in
            calendar.date(byAdding: .day, value: day - 1, to: firstDay)
        }
    }
    
    // 継続日数 (簡易計算)
    private func calculateStreak() -> String {
        return "\(viewModel.workoutHistory.count) Days"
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
                                HStack {
                                    ExerciseRow(exercise: exercise)
                                    Spacer()
                                    
                                    if isSelectionMode {
                                        Button(action: {
                                            viewModel.addExercise(exercise, to: Calendar.current.component(.weekday, from: Date()))
                                            dismiss()
                                        }) {
                                            Image(systemName: "plus.circle.fill")
                                                .font(.title2)
                                                .foregroundColor(.accentColor)
                                                .padding(.leading, 8)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    } else {
                                        // 詳細画面へViewModelを渡す
                                        NavigationLink(destination: ExerciseDetailView(exercise: exercise, viewModel: viewModel)) {
                                            EmptyView()
                                        }
                                        .opacity(0)
                                        .frame(width: 0)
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

// MARK: - 共通部品
struct ExerciseRow: View {
    let exercise: Exercise
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(exercise.name)
                .font(.headline)
                .foregroundColor(.white)
            Text(exercise.part.rawValue)
                .font(.caption)
                .foregroundColor(exercise.part.color)
        }
    }
}

struct CheckButton: View {
    let isCompleted: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                .resizable()
                .frame(width: 32, height: 32)
                .foregroundColor(isCompleted ? .green : .gray.opacity(0.5))
                .background(Circle().fill(Color.black))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 5. 設定・詳細画面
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

// 詳細画面：Google検索、重量保存、画像フォールバック対応
struct ExerciseDetailView: View {
    let exercise: Exercise
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var weightInput: String = ""
    
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // 画像エリア (フォールバック対応)
                    ZStack {
                        if exercise.hasLocalImage {
                            Image(exercise.imageName).resizable().aspectRatio(contentMode: .fill).frame(height: 250).clipped()
                        } else if let urlStr = exercise.imageURL, let url = URL(string: urlStr) {
                            AsyncImage(url: url) { ph in
                                if let img = ph.image {
                                    img.resizable().aspectRatio(contentMode: .fill)
                                } else {
                                    ZStack {
                                        Color.black
                                        Image(systemName: exercise.part.iconName)
                                            .font(.system(size: 80))
                                            .foregroundColor(exercise.part.color.opacity(0.5))
                                    }
                                }
                            }
                            .frame(height: 250).clipped()
                        } else {
                            // 画像がない場合のデフォルト表示
                            ZStack {
                                Color.black
                                Image(systemName: exercise.part.iconName)
                                    .font(.system(size: 80))
                                    .foregroundColor(exercise.part.color.opacity(0.5))
                            }
                            .frame(height: 250).clipped()
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 20) {
                        // タイトル & 部位 & 器具
                        VStack(alignment: .leading, spacing: 10) {
                            Text(exercise.name).font(.system(size: 32, weight: .heavy)).foregroundColor(.white)
                            HStack {
                                Label(exercise.part.rawValue, systemImage: exercise.part.iconName).foregroundColor(exercise.part.color)
                                Spacer()
                                Label(exercise.equipment, systemImage: "dumbbell.fill").foregroundColor(.gray)
                            }
                            .padding().background(Color.cardBackground).cornerRadius(12)
                        }
                        
                        // アクションエリア (重量設定 & Google検索)
                        HStack(spacing: 12) {
                            // 重量設定
                            HStack {
                                Text("Weight:")
                                    .font(.caption).bold().foregroundColor(.gray)
                                TextField("0", text: $weightInput)
                                    .keyboardType(.decimalPad)
                                    .foregroundColor(.white)
                                    .font(.title3.bold())
                                    .multilineTextAlignment(.trailing)
                                    .onChange(of: weightInput) { newValue in
                                        viewModel.updateWeight(for: exercise.name, weight: newValue)
                                    }
                                Text("kg")
                                    .font(.caption).bold().foregroundColor(.gray)
                            }
                            .padding()
                            .background(Color.cardBackground)
                            .cornerRadius(12)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.white.opacity(0.1)))
                            
                            // Google検索ボタン
                            let searchUrl = "https://www.google.com/search?q=\(exercise.name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
                            Link(destination: URL(string: searchUrl)!) {
                                VStack {
                                    Image(systemName: "magnifyingglass")
                                        .font(.title2)
                                    Text("Google")
                                        .font(.caption2).bold()
                                }
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.blue)
                                .cornerRadius(12)
                            }
                        }
                        
                        // 説明文
                        VStack(alignment: .leading, spacing: 8) {
                            Text("POINT").font(.caption).bold().foregroundColor(.accentColor)
                            Text(exercise.description)
                                .font(.body)
                                .lineSpacing(6)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .padding()
                        .background(Color.cardBackground)
                        .cornerRadius(12)
                    }
                    .padding()
                }
            }
        }
        .ignoresSafeArea(edges: .top)
        .onAppear {
            weightInput = viewModel.getWeight(for: exercise.name)
        }
    }
}

struct DaySettingEditor: View {
    @ObservedObject var viewModel: WorkoutViewModel; let weekday: Int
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
