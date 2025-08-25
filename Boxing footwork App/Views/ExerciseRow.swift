import SwiftUI

struct ExerciseRow: View {
    let exercise: Exercise
    let time: Int
    let onDecrease: () -> Void
    let onIncrease: () -> Void
    @State private var showingDetail = false
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: { showingDetail = true }) {
                HStack(spacing: 16) {
                    if let image = UIImage(named: exercise.photoURL) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 48, height: 48)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.gray)
                            .frame(width: 48, height: 48)
                    }
                    
                    Text(exercise.name)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            // Time Controls (unchanged)
            HStack(spacing: 12) {
                Button(action: onDecrease) {
                    Image(systemName: "minus")
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Color(white: 0.2))
                        .clipShape(Circle())
                }
                
                Text(timeString)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 56)
                
                Button(action: onIncrease) {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .frame(width: 32, height: 32)
                        .background(Color(white: 0.2))
                        .clipShape(Circle())
                }
            }
        }
        .sheet(isPresented: $showingDetail) {
            ExerciseDetailView(exercise: exercise)
        }
    }
    
    private var timeString: String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
} 
