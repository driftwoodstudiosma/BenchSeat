import SwiftUI

struct RootView: View {
    var body: some View {
        NavigationStack {
            Palette.background
                .ignoresSafeArea()
                .navigationTitle("Documents")
        }
    }
}

#Preview {
    RootView()
}
