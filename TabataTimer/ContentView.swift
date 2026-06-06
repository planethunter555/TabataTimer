import SwiftUI

struct ContentView: View {
    @StateObject private var timerManager = TimerManager()
    @State private var showSettings = false
    
    var body: some View {
        ZStack {
            // Black background
            Color.black
                .ignoresSafeArea()
            
            VStack {
                // Top section - Total Time
                HStack {
                    VStack(alignment: .leading) {
                        Text("TOTAL TIME")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(timerManager.totalTimeString)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                }
                .padding(.top, 40)
                .padding(.horizontal)
                
                // Phase text and Next phase
                VStack(spacing: 5) {
                    Text(timerManager.phaseText)
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("Next: \(timerManager.nextPhaseText)")
                        .font(.system(size: 18))
                        .foregroundColor(.gray)
                }
                .padding(.top, 10)
                
                Spacer()
                
                // Middle section - Timer with circular progress
                ZStack {
                    // Outer circle (background)
                    Circle()
                        .stroke(lineWidth: 20)
                        .opacity(0.3)
                        .foregroundColor(.white)
                    
                    // Progress circle - color changes based on phase
                    Circle()
                        .trim(from: 0.0, to: CGFloat(1.0 - timerManager.progress))
                        .stroke(style: StrokeStyle(lineWidth: 20, lineCap: .round, lineJoin: .round))
                        .foregroundColor(timerManager.backgroundColor)
                        .rotationEffect(Angle(degrees: 270.0))
                        .animation(.linear(duration: 1.0), value: timerManager.progress)
                    
                    // Time remaining
                    Text(timerManager.timeString)
                        .font(.system(size: 80, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(40)
                
                // Set counter
                Text("Set \(timerManager.currentRound) of \(timerManager.totalRounds)")
                    .font(.title2)
                    .foregroundColor(.white)
                    .padding(.bottom, 20)
                
                Spacer()
                
                // Bottom section - Controls
                VStack(spacing: 20) {
                    // Control buttons
                    HStack(spacing: 40) {
                        // Play button
                        Button(action: {
                            if !timerManager.isRunning {
                                timerManager.startTimer()
                            }
                        }) {
                            Image(systemName: "play.circle.fill")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.white)
                                .opacity(timerManager.isRunning ? 0.5 : 1.0)
                        }
                        .disabled(timerManager.isRunning)
                        
                        // Pause button
                        Button(action: {
                            if timerManager.isRunning {
                                timerManager.pauseTimer()
                            }
                        }) {
                            Image(systemName: "pause.circle.fill")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.white)
                                .opacity(timerManager.isRunning ? 1.0 : 0.5)
                        }
                        .disabled(!timerManager.isRunning)
                        
                        // Reset button
                        Button(action: {
                            timerManager.resetTimer()
                        }) {
                            Image(systemName: "arrow.counterclockwise.circle.fill")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.white)
                        }
                        
                        // Settings button
                        Button(action: {
                            showSettings = true
                        }) {
                            Image(systemName: "gearshape.circle.fill")
                                .resizable()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.white)
                        }
                    }
                    .padding(.bottom, 10)
                    
                    // Sound and Vibration toggles
                    HStack(spacing: 30) {
                        Toggle(isOn: Binding(
                            get: { timerManager.soundEnabled },
                            set: { timerManager.soundEnabled = $0 }
                        )) {
                            Label("Sound", systemImage: "speaker.wave.2.fill")
                                .foregroundColor(.white)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                        
                        Toggle(isOn: Binding(
                            get: { timerManager.vibrationEnabled },
                            set: { timerManager.vibrationEnabled = $0 }
                        )) {
                            Label("Vibrate", systemImage: "iphone.radiowaves.left.and.right")
                                .foregroundColor(.white)
                        }
                        .toggleStyle(SwitchToggleStyle(tint: .blue))
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 30)
                }
            }
            .padding()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(timerManager: timerManager)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
