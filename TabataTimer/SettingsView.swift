import SwiftUI

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var timerManager: TimerManager
    
    @State private var warmUpTime: String
    @State private var workTime: String
    @State private var restTime: String
    @State private var totalRounds: String
    
    init(timerManager: TimerManager) {
        self.timerManager = timerManager
        _warmUpTime = State(initialValue: String(timerManager.warmUpTime))
        _workTime = State(initialValue: String(timerManager.workTime))
        _restTime = State(initialValue: String(timerManager.restTime))
        _totalRounds = State(initialValue: String(timerManager.totalRounds))
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Tabata Timer Settings")) {
                    HStack {
                        Text("Warm Up Time (sec)")
                        Spacer()
                        TextField("Warm Up Time", text: $warmUpTime)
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
                        Text("Total Sets")
                        Spacer()
                        TextField("Total Sets", text: $totalRounds)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
                
                Section {
                    Button("Reset to Default") {
                        warmUpTime = "30"
                        workTime = "20"
                        restTime = "10"
                        totalRounds = "8"
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundColor(.blue)
                }
                
                Section(footer: Text("Standard Tabata is 20 seconds of work followed by 10 seconds of rest, repeated 8 times. A warm-up period is recommended before starting intense exercise.")) {
                    Button("Save Settings") {
                        saveSettings()
                        presentationMode.wrappedValue.dismiss()
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .foregroundColor(.blue)
                    .padding(.vertical, 5)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        saveSettings()
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func saveSettings() {
        if let warmUp = Int(warmUpTime), warmUp > 0 {
            timerManager.warmUpTime = warmUp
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
