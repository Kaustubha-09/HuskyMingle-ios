import SwiftUI

/// Brand-colored chip for tags / hashtags / interests.
struct HMChip: View {
    let text: String
    var body: some View {
        Text(text).chipStyle()
    }
}
