//
//  ReflectionViewModel.swift
//  MindHealthAPP
//
//  Created by D K on 27.07.2025.
//

// MARK: - ReflectionViewModel.swift
import Foundation

class ReflectionViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var currentQuestion: String?
    @Published var thoughtText: String = ""
    @Published var allQuestionsAnsweredToday: Bool = false
    
    // MARK: - Private Properties
    private var availableQuestions: [String] = []
    
    private let allQuestions: [String] = [
        "What is one small thing you can do right now to feel more in control?",
        "What emotion are you feeling, and where do you feel it in your body?",
        "If you could let go of one worry, what would it be?",
        "What's one thing that went well today, no matter how small?",
        "What environment helps you concentrate best?",
        "Who is someone you can reach out to for support?",
        "What's a simple pleasure you can enjoy in the next hour?",
        "What is your mind telling you? Is it a fact or an opinion?",
        "What are you grateful for in this exact moment?",
        "What boundary could you set to protect your peace?"
    ]
    
    init() {
        loadTodaysQuestions()
    }
    
    // MARK: - Public Methods
    
    func nextQuestion() {
        // Сохраняем предыдущий ответ, если он есть
        if let question = currentQuestion, !thoughtText.isEmpty {
            let newAnswer = ReflectionAnswer(id: UUID(), question: question, answer: thoughtText, date: Date())
            StorageService.shared.saveAnswer(newAnswer)
        }
        
        // Очищаем поле ввода
        thoughtText = ""
        
        // Показываем следующий вопрос или экран завершения
        if !availableQuestions.isEmpty {
            currentQuestion = availableQuestions.removeFirst()
        } else {
            allQuestionsAnsweredToday = true
            currentQuestion = nil
        }
    }
    
    // MARK: - Private Logic
    
    private func loadTodaysQuestions() {
        let allAnswers = StorageService.shared.loadAnswers()
        
        // Фильтруем ответы, оставленные сегодня
        let todaysAnswers = allAnswers.filter {
            Calendar.current.isDateInToday($0.date)
        }
        let answeredQuestions = todaysAnswers.map { $0.question }
        
        // Получаем список вопросов, на которые еще не отвечали сегодня
        self.availableQuestions = allQuestions.filter { !answeredQuestions.contains($0) }
        
        // Загружаем первый доступный вопрос
        if !availableQuestions.isEmpty {
            self.currentQuestion = availableQuestions.removeFirst()
        } else {
            allQuestionsAnsweredToday = true
        }
    }
}
