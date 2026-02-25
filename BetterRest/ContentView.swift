//
//  ContentView.swift
//  BetterRest
//
//  Created by Guriqbal Singh Amroke on 19.02.26.
//

import CoreML
import SwiftUI

struct ContentView: View {
    @State private var sleepAmount = 8.0
    @State private var wakeUp = ContentView.defaultWakeUpTime
    @State private var coffeeAmount = 1

    static var defaultWakeUpTime: Date {
        var dateComponents = DateComponents()
        dateComponents.hour = 7
        dateComponents.minute = 0
        return Calendar.current.date(from: dateComponents) ?? .now
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("When do you want to wake up?") {
                    DatePicker("Please enter time", selection: $wakeUp, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                }
                Section("Desired amount of sleep") {
                    Stepper("\(sleepAmount.formatted()) hours", value: $sleepAmount, in:
                        4 ... 12, step: 0.25)
                }
                Section("How many cups of coffee do you drink?") {
                    Picker("Numbers of Cups", selection: $coffeeAmount) {
                        ForEach(1 ..< 20) {
                            Text("\($0) cup\($0 == 1 ? "" : "s")")
                        }
                    }
                }
                Section("Recommended bedtime:") {
                    Text(calculateBedTime())
                        .font(.title)
                }
            }.navigationTitle("BetterRest")
        }
    }

    func calculateBedTime() -> String {
        do {
            let config = MLModelConfiguration()
            let model = try SleepCalculator(configuration: config)

            let components = Calendar.current.dateComponents([.hour, .minute], from: wakeUp)
            let hour = (components.hour ?? 0) * 60 * 60
            let minute = (components.minute ?? 0) * 60

            let prediction = try model.prediction(coffee: Double(coffeeAmount), estimatedSleep: sleepAmount, wake: Double(hour + minute))

            let sleepTime = wakeUp - prediction.actualSleep
            return sleepTime.formatted(date: .omitted, time: .shortened)
        } catch {
            return "N/A"
        }
    }
}

#Preview {
    ContentView()
}
