import SwiftUI

struct SkiAreaListScreen: View {
    var body: some View {
        ContentUnavailableView(
            "Coming Soon",
            systemImage: "ski.goggles",
            description: Text("The ski area list will appear here.")
        )
    }
}
