import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var timerManager: TimerManager
    
    @State private var prepareTime: String
    @State private var workTime: String
    @State private var restTime: String
    @State private var totalRounds: String
    
    init(timerManager: TimerManager) {
        self.timerManager = timerManager
        _prepareTime = State(initialValue: String(timerManager.prepareTime))
        _workTime = State(initialValue: String(timerManager.workTime))
        _restTime = State(initialValue: String(timerManager.restTime))
        _totalRounds = State(initialValue: String(timerManager.totalRounds))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tabata Settings")) {
                    HStack {
                        Text("Prepare Time (sec)")
                        Spacer()
                        TextField("Prepare Time", text: $prepareTime)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text("Work Time (sec)")
                        Spacer()
                        TextField("Work Time", text: $workTime)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text("Rest Time (sec)")
                        Spacer()
                        TextField("Rest Time", text: $restTime)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                    
                    HStack {
                        Text("Total Rounds")
                        Spacer()
                        TextField("Total Rounds", text: $totalRounds)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
                
                Section {
                    Button("Reset to Default") {
                        prepareTime = "5"
                        workTime = "20"
                        restTime = "10"
                        totalRounds = "8"
                    }
                }
                
                Section(footer: Text("Standard Tabata is 20 seconds of work followed by 10 seconds of rest, repeated 8 times.")) {
                    Button("Save Settings") {
                        saveSettings()
                        presentationMode.wrappedValue.dismiss()
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundColor(.blue)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func saveSettings() {
        if let prepare = Int(prepareTime), prepare > 0 {
            timerManager.prepareTime = prepare
        }
        
        if let work = Int(workTime), work > 0 {
            timerManager.workTime = work
        }
        
        if let rest = Int(restTime), rest > 0 {
            timerManager.restTime = rest
        }
        
        if let rounds = Int(totalRounds), rounds > 0 {
            timerManager.totalRounds = rounds
        }
        
        // Reset the timer with new settings
        timerManager.resetTimer()
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(timerManager: TimerManager())
    }
}
