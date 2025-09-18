//
//  BodyScanViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

import Foundation
// MARK: - BodyScanViewModel.swift
import Foundation

// Модель для одного шага сканирования
struct BodyScanStep: Identifiable, Equatable {
    let id = UUID()
    let title: String
    let instruction: String
}

class BodyScanViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var currentStepIndex = 0
    
    // MARK: - Computed Properties
    var currentStep: BodyScanStep {
        steps[currentStepIndex]
    }
    
    var isFirstStep: Bool {
        currentStepIndex == 0
    }
    
    var isLastStep: Bool {
        currentStepIndex == steps.count - 1
    }
    
    // MARK: - Steps Data
    // 5 практик для снятия напряжения
    let steps: [BodyScanStep] = [
        BodyScanStep(
            title: "Step 1: Feet & Toes",
            instruction: "Focus on your feet. Notice any sensations – warmth, coolness, tingling, or pressure. Wiggle your toes, feeling each one. Take a deep breath and release any tension you find here."
        ),
        BodyScanStep(
            title: "Step 2: Legs & Hips",
            instruction: "Move your awareness up to your legs. Feel the contact with the chair or floor. Notice your calves, shins, and thighs. Are your hips tight? Breathe into that space and let it soften."
        ),
        BodyScanStep(
            title: "Step 3: Abdomen & Back",
            instruction: "Bring your focus to your stomach and lower back. Let your belly be soft. Notice the gentle rise and fall with each breath. Release any clenching in your back muscles."
        ),
        BodyScanStep(
            title: "Step 4: Hands & Arms",
            instruction: "Scan your hands and arms. Open and close your fists gently. Feel the energy in your fingertips. Let your shoulders drop away from your ears, releasing any weight you're carrying."
        ),
        BodyScanStep(
            title: "Step 5: Neck & Face",
            instruction: "Bring awareness to your neck, jaw, and face. Relax your jaw, letting your teeth part slightly. Soften the muscles around your eyes and forehead. Take one final, deep breath, and feel a wave of calm wash over you."
        )
    ]
    
    // MARK: - Public Methods
    func goToNextStep() {
        guard !isLastStep else { return }
        currentStepIndex += 1
    }
    
    func goToPreviousStep() {
        guard !isFirstStep else { return }
        currentStepIndex -= 1
    }
}
