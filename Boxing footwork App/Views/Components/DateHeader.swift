import SwiftUI

struct DateHeader: View {
    private let date = Date()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(formattedDate)
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(.gray)
            Text(formattedDay)
                .font(.system(size: 48, weight: .bold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 20)
    }
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM"
        return formatter.string(from: date).uppercased()
    }
    
    private var formattedDay: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        return formatter.string(from: date)
    }
}

#Preview {
    DateHeader()
        .background(Color.black)
} 