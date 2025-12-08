//
//  ViewModel.swift
//  GymRoutine
//
//  Created by 原　颯登 on 2025/11/29.
//

import Foundation
import SwiftUI
import Combine

class WorkoutViewModel: ObservableObject {
    // ----------------------------
    // スケジュール & メニュー
    // ----------------------------
    @Published var weeklySchedule: [Int: Set<BodyPart>] = [:] { didSet { saveSchedule() } }
    @Published var userMenus: [Int: [Exercise]] = [:] { didSet { saveUserMenus() } }
    
    // ----------------------------
    // 今日の記録 & 履歴 & 重量設定
    // ----------------------------
    @Published var completedMachinesLog: [String: Set<String>] = [:] { didSet { saveMachineLog(); updateHistory() } }
    @Published var workoutHistory: [WorkoutRecord] = [] // カレンダー用
    
    // 種目ごとの重量設定 (種目名: 重量文字列)
    @Published var exerciseWeights: [String: String] = [:] { didSet { saveWeights() } }
    
    // ----------------------------
    // タイマー機能
    // ----------------------------
    @Published var showTimer = false
    @Published var isTimerRunning = false
    @Published var timeRemaining = 90 // 秒
    private var timer: AnyCancellable?
    
    // 保存キー
    private let kSchedule = "WeeklyBodyPartSchedule"
    private let kMenus = "UserWeeklyMenus"
    private let kLog = "CompletedMachinesLog"
    private let kHistory = "WorkoutHistory"
    private let kWeights = "ExerciseWeights"
    
    init() {
        loadData()
    }
    
    // MARK: - Logic: Timer
    func startTimer(duration: Int) {
        timeRemaining = duration
        showTimer = true
        isTimerRunning = true
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.isTimerRunning = false
                self.timer?.cancel()
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
        }
    }
    
    func toggleTimer() {
        if isTimerRunning {
            isTimerRunning = false
            timer?.cancel()
        } else {
            startTimer(duration: timeRemaining)
        }
    }
    
    func stopTimer() {
        showTimer = false
        isTimerRunning = false
        timer?.cancel()
    }
    
    func addTime(_ seconds: Int) {
        timeRemaining += seconds
    }
    
    func timeString(time: Int) -> String {
        let min = time / 60
        let sec = time % 60
        return String(format: "%02d:%02d", min, sec)
    }
    
    // MARK: - Logic: Workout Data
    func getTodayExercises() -> [Exercise] {
        let weekday = Calendar.current.component(.weekday, from: Date())
        if let menu = userMenus[weekday], !menu.isEmpty { return menu }
        return generateDefaultMenu(for: weekday)
    }
    
    private func generateDefaultMenu(for weekday: Int) -> [Exercise] {
        let parts = Array(weeklySchedule[weekday] ?? [])
        return WorkoutData.getDefaultExercises(for: parts)
    }
    
    // MARK: - Logic: Reorder
    func reorderTodayExercises(from source: IndexSet, to destination: Int) {
        let weekday = Calendar.current.component(.weekday, from: Date())
        var currentExercises = getTodayExercises()
        currentExercises.move(fromOffsets: source, toOffset: destination)
        userMenus[weekday] = currentExercises
    }
    
    // MARK: - Logic: Weights (重量管理)
    func updateWeight(for exerciseName: String, weight: String) {
        exerciseWeights[exerciseName] = weight
    }
    
    func getWeight(for exerciseName: String) -> String {
        return exerciseWeights[exerciseName] ?? ""
    }
    
    // MARK: - Logic: Progress & History
    private var todayString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
    
    func toggleMachine(_ machineName: String) {
        var currentSet = completedMachinesLog[todayString] ?? []
        if currentSet.contains(machineName) { currentSet.remove(machineName) } else { currentSet.insert(machineName) }
        completedMachinesLog[todayString] = currentSet
    }
    
    func isMachineCompleted(_ machineName: String) -> Bool {
        return completedMachinesLog[todayString]?.contains(machineName) ?? false
    }
    
    func getProgressCount(for part: BodyPart) -> Int {
        let completed = completedMachinesLog[todayString] ?? []
        let exercises = WorkoutData.allExercises.filter { $0.part == part }
        let count = exercises.filter { completed.contains($0.name) }.count
        return count
    }
    
    func getPartProgress(part: BodyPart) -> Double {
        let count = getProgressCount(for: part)
        let target = part.targetCount
        return target > 0 ? Double(count) / Double(target) : 0
    }
    
    func isPartCompleted(_ part: BodyPart) -> Bool {
        return getPartProgress(part: part) >= 1.0
    }
    
    var completedPartsCount: Int {
        return BodyPart.allCases.filter { part in
            guard part.targetCount > 0 else { return false }
            return isPartCompleted(part)
        }.count
    }
    
    private func updateHistory() {
        let completedParts = BodyPart.allCases.filter { isPartCompleted($0) }
        
        if let index = workoutHistory.firstIndex(where: { $0.dateString == todayString }) {
            if completedParts.isEmpty {
                 workoutHistory.remove(at: index)
            } else {
                workoutHistory[index] = WorkoutRecord(dateString: todayString, completedParts: Set(completedParts))
            }
        } else if !completedParts.isEmpty {
            let newRecord = WorkoutRecord(dateString: todayString, completedParts: Set(completedParts))
            workoutHistory.append(newRecord)
        }
        saveHistory()
    }
    
    // MARK: - Logic: Schedule Editing
    func updateMenu(for weekday: Int, exercises: [Exercise]) { userMenus[weekday] = exercises }
    
    func addExercise(_ exercise: Exercise, to weekday: Int) {
        var currentMenu = userMenus[weekday] ?? generateDefaultMenu(for: weekday)
        
        // 重複していなければ追加
        if !currentMenu.contains(where: { $0.name == exercise.name }) {
            currentMenu.append(exercise)
            
            // 【修正】追加後に部位順（BodyPartの定義順）でソートして、まとまりを作る
            currentMenu.sort { ex1, ex2 in
                let idx1 = BodyPart.allCases.firstIndex(of: ex1.part) ?? 999
                let idx2 = BodyPart.allCases.firstIndex(of: ex2.part) ?? 999
                return idx1 < idx2
            }
            
            userMenus[weekday] = currentMenu
        }
    }
    
    func setParts(_ parts: Set<BodyPart>, for weekday: Int) {
        weeklySchedule[weekday] = parts
        userMenus[weekday] = WorkoutData.getDefaultExercises(for: Array(parts))
    }
    
    func togglePart(_ part: BodyPart, for weekday: Int) {
        var set = weeklySchedule[weekday] ?? []
        if set.contains(part) { set.remove(part) } else { set.insert(part) }
        setParts(set, for: weekday)
    }
    
    func hasPart(_ part: BodyPart, on weekday: Int) -> Bool { weeklySchedule[weekday]?.contains(part) ?? false }
    
    // MARK: - Helpers
    func getWeekdayLabel(for index: Int) -> String {
        let formatter = DateFormatter(); formatter.locale = Locale(identifier: "ja_JP"); return formatter.shortWeekdaySymbols[index - 1]
    }
    
    // MARK: - Persistence
    private func loadData() {
        if let d = UserDefaults.standard.data(forKey: kSchedule), let v = try? JSONDecoder().decode([Int: Set<BodyPart>].self, from: d) { weeklySchedule = v } else { weeklySchedule = [1:[], 2:[.shoulder,.abs], 3:[], 4:[.legs,.arms], 5:[], 6:[.chest,.back], 7:[]] }
        if let d = UserDefaults.standard.data(forKey: kMenus), let v = try? JSONDecoder().decode([Int: [Exercise]].self, from: d) { userMenus = v }
        if let d = UserDefaults.standard.data(forKey: kLog), let v = try? JSONDecoder().decode([String: Set<String>].self, from: d) { completedMachinesLog = v }
        if let d = UserDefaults.standard.data(forKey: kHistory), let v = try? JSONDecoder().decode([WorkoutRecord].self, from: d) { workoutHistory = v }
        if let d = UserDefaults.standard.data(forKey: kWeights), let v = try? JSONDecoder().decode([String: String].self, from: d) { exerciseWeights = v }
    }
    
    private func saveSchedule() { if let d = try? JSONEncoder().encode(weeklySchedule) { UserDefaults.standard.set(d, forKey: kSchedule) } }
    private func saveUserMenus() { if let d = try? JSONEncoder().encode(userMenus) { UserDefaults.standard.set(d, forKey: kMenus) } }
    private func saveMachineLog() { if let d = try? JSONEncoder().encode(completedMachinesLog) { UserDefaults.standard.set(d, forKey: kLog) } }
    private func saveHistory() { if let d = try? JSONEncoder().encode(workoutHistory) { UserDefaults.standard.set(d, forKey: kHistory) } }
    private func saveWeights() { if let d = try? JSONEncoder().encode(exerciseWeights) { UserDefaults.standard.set(d, forKey: kWeights) } }
}
