import SwiftUI
import Combine
import AVFoundation
import UIKit
import BackgroundTasks

class TimerManager: ObservableObject {
    // Timer phases
    enum Phase {
        case warmUp
        case work
        case rest
        case finished
        
        var text: String {
            switch self {
            case .warmUp: return "WARM UP"
            case .work: return "WORK"
            case .rest: return "REST"
            case .finished: return "FINISHED"
            }
        }
        
        var color: Color {
            switch self {
            case .warmUp: return Color.orange
            case .work: return Color.red
            case .rest: return Color.blue
            case .finished: return Color.gray
            }
        }
    }
    
    // Published properties for UI updates
    @Published var currentPhase: Phase = .warmUp
    @Published var timeRemaining: Int = 5 // Default warm up time
    @Published var currentRound: Int = 1
    @Published var isRunning: Bool = false
    @Published var soundEnabled: Bool = true
    @Published var vibrationEnabled: Bool = true
    
    // Tabata settings (customizable)
    @Published var warmUpTime: Int = 5
    @Published var workTime: Int = 20
    @Published var restTime: Int = 10
    @Published var totalRounds: Int = 8
    
    // Computed properties for UI
    var phaseText: String {
        return currentPhase.text
    }
    
    var backgroundColor: Color {
        return currentPhase.color
    }
    
    var timeString: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // Get the next phase name
    var nextPhaseText: String {
        switch currentPhase {
        case .warmUp:
            return "WORK"
        case .work:
            return currentRound < totalRounds ? "REST" : "FINISHED"
        case .rest:
            return "WORK"
        case .finished:
            return "WARM UP"
        }
    }
    
    // Calculate total workout time
    var totalTimeString: String {
        let totalSeconds = calculateTotalTime()
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // Calculate total time in seconds
    private func calculateTotalTime() -> Int {
        let workRestCycles = totalRounds - 1
        let totalWorkTime = workTime * totalRounds
        let totalRestTime = restTime * workRestCycles
        return warmUpTime + totalWorkTime + totalRestTime
    }
    
    // Progress from 0.0 to 1.0 for the current phase
    var progress: Double {
        let totalTime: Double
        switch currentPhase {
        case .warmUp:
            totalTime = Double(warmUpTime)
        case .work:
            totalTime = Double(workTime)
        case .rest:
            totalTime = Double(restTime)
        case .finished:
            return 1.0
        }
        
        return 1.0 - (Double(timeRemaining) / totalTime)
    }
    
    // Timer properties
    private var cancellables = Set<AnyCancellable>()
    private var timer: AnyCancellable?
    private var backgroundTask: UIBackgroundTaskIdentifier = .invalid
    private var backgroundAudioPlayer: AVAudioPlayer?
    
    // Audio players for different sounds
    private var generalBeepPlayer: AVAudioPlayer?
    private var workBeepPlayer: AVAudioPlayer?
    private var restBeepPlayer: AVAudioPlayer?
    
    // Sound setup
    private func setupAudioPlayer() {
        // Load general beep sound
        if let soundData = NSDataAsset(name: "beep")?.data {
            do {
                generalBeepPlayer = try AVAudioPlayer(data: soundData)
                generalBeepPlayer?.prepareToPlay()
                print("General beep sound loaded successfully")
            } catch {
                print("Error loading general beep sound: \(error.localizedDescription)")
            }
        } else {
            print("General beep sound asset not found")
        }
        
        // Load work transition beep sound
        if let workSoundData = NSDataAsset(name: "workBeep")?.data {
            do {
                workBeepPlayer = try AVAudioPlayer(data: workSoundData)
                workBeepPlayer?.prepareToPlay()
                print("Work beep sound loaded successfully")
            } catch {
                print("Error loading work beep sound: \(error.localizedDescription)")
            }
        } else {
            print("Work beep sound asset not found")
        }
        
        // Load rest transition beep sound
        if let restSoundData = NSDataAsset(name: "restBeep")?.data {
            do {
                restBeepPlayer = try AVAudioPlayer(data: restSoundData)
                restBeepPlayer?.prepareToPlay()
                print("Rest beep sound loaded successfully")
            } catch {
                print("Error loading rest beep sound: \(error.localizedDescription)")
            }
        } else {
            print("Rest beep sound asset not found")
        }
    }
    
    init() {
        setupAudioSession()
        setupAudioPlayer()
        resetTimer()
    }

    deinit {
        UIApplication.shared.isIdleTimerDisabled = false
        NotificationCenter.default.removeObserver(self)
    }
    
    // Configure AVAudioSession for proper sound playback
    private func setupAudioSession() {
        do {
            // Configure for playback in silent mode and background
            try AVAudioSession.sharedInstance().setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers, .duckOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
            
            // Enable background audio
            UIApplication.shared.beginReceivingRemoteControlEvents()
            
            // Create silent audio player to keep app running in background
            setupSilentAudioPlayer()
            
            print("AVAudioSession configured successfully for silent mode and background playback")
        } catch {
            print("Failed to configure AVAudioSession: \(error.localizedDescription)")
        }
        
        // Register for app lifecycle notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
    }
    
    // Create a silent audio player that keeps the app running in background
    private func setupSilentAudioPlayer() {
        // Create a silent sound file (1 second of silence)
        let silenceData = Data(count: 44100 * 2) // 1 second of silence (44.1kHz, 16-bit)
        do {
            backgroundAudioPlayer = try AVAudioPlayer(data: silenceData)
            backgroundAudioPlayer?.numberOfLoops = -1 // Loop indefinitely
            backgroundAudioPlayer?.volume = 0.01 // Nearly silent
            backgroundAudioPlayer?.prepareToPlay()
            print("Silent audio player created successfully")
        } catch {
            print("Failed to create silent audio player: \(error.localizedDescription)")
        }
    }
    
    // Handle app entering background
    @objc private func handleAppDidEnterBackground() {
        if isRunning {
            // Start background task
            backgroundTask = UIApplication.shared.beginBackgroundTask { [weak self] in
                self?.endBackgroundTask()
            }
            
            // Start playing silent audio to keep app active
            backgroundAudioPlayer?.play()
            
            print("App entered background - background task started")
        }
    }
    
    // Handle app returning to foreground
    @objc private func handleAppWillEnterForeground() {
        // Stop silent audio player
        backgroundAudioPlayer?.stop()
        
        // End background task if active
        endBackgroundTask()
        
        print("App entered foreground - background task ended")
    }
    
    private func endBackgroundTask() {
        if backgroundTask != .invalid {
            UIApplication.shared.endBackgroundTask(backgroundTask)
            backgroundTask = .invalid
        }
    }
    
    // Toggle sound on/off
    func toggleSound() {
        soundEnabled.toggle()
    }
    
    // Toggle vibration on/off
    func toggleVibration() {
        vibrationEnabled.toggle()
    }
    
    func startTimer() {
        guard !isRunning else { return }
        
        isRunning = true
        UIApplication.shared.isIdleTimerDisabled = true
        
        // Start playing silent audio if in background
        if UIApplication.shared.applicationState == .background {
            backgroundAudioPlayer?.play()
        }
        
        // Use DispatchSourceTimer instead of Timer.publish for better background reliability
        let queue = DispatchQueue.global(qos: .userInteractive)
        let timer = DispatchSource.makeTimerSource(queue: queue)
        
        timer.schedule(deadline: .now() + 1.0, repeating: 1.0)
        timer.setEventHandler { [weak self] in
            guard let self = self else { return }
            
            // Execute timer logic on main thread
            DispatchQueue.main.async {
                if self.timeRemaining > 0 {
                    self.timeRemaining -= 1
                    
                    // Play countdown sounds
                    if self.timeRemaining <= 3 && self.timeRemaining > 0 {
                        // Special countdown for transitions to Work or Rest - only play once at 3 seconds
                        if self.timeRemaining == 3 {
                            if (self.currentPhase == .warmUp && self.nextPhaseText == "WORK") ||
                               (self.currentPhase == .rest && self.nextPhaseText == "WORK") {
                                // Transitioning to Work
                                self.notifyCountdown(transitionType: .toWork)
                            } else if (self.currentPhase == .work && self.nextPhaseText == "REST") {
                                // Transitioning to Rest
                                self.notifyCountdown(transitionType: .toRest)
                            }
                        } else {
                            // Regular countdown for other seconds (2, 1)
                            self.notifyCountdown(transitionType: .none)
                        }
                    }
                } else {
                    self.moveToNextPhase()
                }
            }
        }
        
        // Store the timer and start it
        self.timer = AnyCancellable {
            timer.cancel()
        }
        timer.resume()
    }
    
    func pauseTimer() {
        isRunning = false
        UIApplication.shared.isIdleTimerDisabled = false
        timer?.cancel()
        timer = nil
        
        // Stop silent audio player if playing
        backgroundAudioPlayer?.stop()
        
        // End background task if active
        endBackgroundTask()
    }
    
    func resetTimer() {
        pauseTimer()
        currentPhase = .warmUp
        timeRemaining = warmUpTime
        currentRound = 1
    }
    
    private func moveToNextPhase() {
        // Only play general sound for phase changes, as work/rest sounds are now only played at 3-second mark
        notifyPhaseChange(transitionType: .none)
        
        // Update phase and time
        switch currentPhase {
        case .warmUp:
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
    
    // Transition types for different sounds
    enum TransitionType {
        case none
        case toWork
        case toRest
    }
    
    // Notify user of phase change with sound and/or vibration
    private func notifyPhaseChange(transitionType: TransitionType) {
        if soundEnabled {
            switch transitionType {
            case .toWork:
                playWorkSound()
            case .toRest:
                playRestSound()
            case .none:
                playGeneralSound()
            }
        }
        
        if vibrationEnabled {
            vibrate(isTransition: transitionType != .none)
        }
    }
    
    // Notify user of countdown with sound and/or vibration
    private func notifyCountdown(transitionType: TransitionType) {
        if soundEnabled {
            switch transitionType {
            case .toWork:
                playWorkSound(timeRemaining: timeRemaining)
            case .toRest:
                playRestSound(timeRemaining: timeRemaining)
            case .none:
                playGeneralSound(volume: 0.7)
            }
        }
        
        if vibrationEnabled && timeRemaining == 3 {
            // Only vibrate on the first countdown notification
            vibrate(isTransition: transitionType != .none)
        }
    }
    
    // Play general beep sound
    private func playGeneralSound(volume: Float = 1.0, pitch: Float = 1.0) {
        guard let player = generalBeepPlayer else {
            print("General audio player not available")
            return
        }
        
        player.volume = volume
        player.rate = pitch
        player.currentTime = 0
        player.play()
    }
    
    // Play work transition sound
    private func playWorkSound(timeRemaining: Int = 0) {
        guard let player = workBeepPlayer else {
            // Fallback to general sound if work sound is not available
            playGeneralSound(volume: 1.0, pitch: timeRemaining == 1 ? 1.5 : 1.0)
            return
        }
        
        player.volume = 1.0
        // Increase pitch for final countdown
        player.rate = timeRemaining == 1 ? 1.5 : 1.0
        player.currentTime = 0
        player.play()
    }
    
    // Play rest transition sound
    private func playRestSound(timeRemaining: Int = 0) {
        guard let player = restBeepPlayer else {
            // Fallback to general sound if rest sound is not available
            playGeneralSound(volume: 1.0, pitch: timeRemaining == 1 ? 1.5 : 1.0)
            return
        }
        
        player.volume = 1.0
        // Increase pitch for final countdown
        player.rate = timeRemaining == 1 ? 1.5 : 1.0
        player.currentTime = 0
        player.play()
    }
    
    // Vibrate device
    private func vibrate(isTransition: Bool = false) {
        let generator = UINotificationFeedbackGenerator()
        
        if isTransition {
            // Stronger vibration for transitions
            generator.notificationOccurred(.error)
        } else {
            // Normal vibration for regular countdown
            generator.notificationOccurred(.warning)
        }
    }
}
