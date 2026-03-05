import SwiftUI

struct SkiAreaListScreen: View {
    var body: some View {
        ContentUnavailableView {
            VStack(spacing: 16) {
                Image("sad_skis")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 120)
                Text("Coming Soon")
                    .font(.title2.bold())
            }
        } description: {
            Text("The ski area list will appear here.")
        }
    }
}
