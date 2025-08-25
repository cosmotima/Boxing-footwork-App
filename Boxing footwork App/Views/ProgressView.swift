import SwiftUI
import Charts

struct ProgressView: View {
    @StateObject private var historyManager = WorkoutHistoryManager.shared
    
    var body: some View {
        VStack {
            Text("Progress Rate")
                .font(.headline)
                .padding()
            
            ProgressChart(progressData: historyManager.progressData())
                .frame(height: 300)
                .padding()
        }
        .navigationTitle("Progress")
    }
}

struct ProgressChart: View {
    let progressData: [Double]
    
    var body: some View {
        Chart {
            ForEach(progressData.indices, id: \.self) { index in
                BarMark(
                    x: .value("Day", index),
                    y: .value("Progress", progressData[index])
                )
            }
        }
    }
} 