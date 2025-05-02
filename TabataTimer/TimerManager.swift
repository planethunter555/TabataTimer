import SwiftUI
import Combine
import AVFoundation

class TimerManager: ObservableObject {
    // Timer phases
    enum Phase {
        case prepare
        case work
        case rest
        case finished
        
        var text: String {
            switch self {
            case .prepare: return "PREPARE"
            case .work: return "WORK"
            case .rest: return "REST"
            case .finished: return "FINISHED"
            }
        }
        
        var color: UIColor {
            switch self {
            case .prepare: return UIColor.systemBlue
            case .work: return UIColor.systemRed
            case .rest: return UIColor.systemGreen
            case .finished: return UIColor.systemGray
            }
        }
    }
    
    // Published properties for UI updates
    @Published var currentPhase: Phase = .prepare
    @Published var timeRemaining: Int = 5 // Default prepare time
    @Published var currentRound: Int = 1
    @Published var isRunning: Bool = false
    
    // Tabata settings (customizable)
    @Published var prepareTime: Int = 5
    @Published var workTime: Int = 20
    @Published var restTime: Int = 10
    @Published var totalRounds: Int = 8
    
    // Computed properties for UI
    var phaseText: String {
        return currentPhase.text
    }
    
    var backgroundColor: UIColor {
        return currentPhase.color
    }
    
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // Timer properties
    private var cancellables = Set<AnyCancellable>()
    private var timer: AnyCancellable?
    private var audioPlayer: AVAudioPlayer?
    
    // Sound setup
    private func setupAudioPlayer() {
        // Try to get the beep sound from assets
        if let soundData = NSDataAsset(name: "beep")?.data {
            do {
                audioPlayer = try AVAudioPlayer(data: soundData)
                audioPlayer?.prepareToPlay()
            } catch {
                print("Error loading sound: \(error.localizedDescription)")
            }
        } else {
            print("Beep sound asset not found")
        }
    }
    
    init() {
        setupAudioPlayer()
        resetTimer()
    }
    
    func startTimer() {
        guard !isRunning else { return }
        
        isRunning = true
        
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                    
                    // Play sound when 3 seconds or less remain
                    if self.timeRemaining <= 3 && self.timeRemaining > 0 {
                        self.playSound()
                    }
                } else {
                    self.moveToNextPhase()
                }
            }
        
        cancellables.insert(timer!)
    }
    
    func pauseTimer() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }
    
    func resetTimer() {
        pauseTimer()
        currentPhase = .prepare
        timeRemaining = prepareTime
        currentRound = 1
    }
    
    private func moveToNextPhase() {
        playSound()
        
        switch currentPhase {
        case .prepare:
            currentPhase = .work
            timeRemaining = workTime
            
        case .work:
            if currentRound < totalRounds {
                currentPhase = .rest
                timeRemaining = restTime
            } else {
                currentPhase = .finished
                timeRemaining = 0
                pauseTimer()
            }
            
        case .rest:
            currentRound += 1
            currentPhase = .work
            timeRemaining = workTime
            
        case .finished:
            resetTimer()
        }
    }
    
    private func playSound() {
        guard let player = audioPlayer else {
            print("Audio player not available")
            return
        }
        
        player.currentTime = 0
        player.play()
    }
}
