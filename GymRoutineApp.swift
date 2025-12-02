//
//  GymRoutineApp.swift
//  GymRoutine
//
//  Created by 原　颯登 on 2025/11/29.
//

import SwiftUI

@main
struct GymRoutineApp: App {
    @StateObject private var viewModel = WorkoutViewModel()
    
    var body: some Scene {
        WindowGroup {
            MainTabView(viewModel: viewModel)
        }
    }
}
