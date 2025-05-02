import SwiftUI

struct ContentView: View {
    @StateObject private var timerManager = TimerManager()
    @State private var showSettings = false
    
    var body: some View {
        ZStack {
            Color(timerManager.backgroundColor)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text(timerManager.phaseText)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                
                Text(timerManager.timeString)
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Round \(timerManager.currentRound) of \(timerManager.totalRounds)")
                    .font(.title2)
                    .foregroundColor(.white)
                
                HStack(spacing: 30) {
                    Button(action: {
                        if timerManager.isRunning {
                            timerManager.pauseTimer()
                        } else {
                            timerManager.startTimer()
                        }
                    }) {
                        Image(systemName: timerManager.isRunning ? "pause.circle.fill" : "play.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.white)
                    }
                    
                    Button(action: {
                        timerManager.resetTimer()
                    }) {
                        Image(systemName: "arrow.counterclockwise.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.white)
                    }
                }
                
                Button(action: {
                    showSettings = true
                }) {
                    Text("Settings")
                        .font(.title3)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(10)
                        .foregroundColor(.white)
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
