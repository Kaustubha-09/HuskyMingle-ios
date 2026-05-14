import SwiftUI

/// Primary CTA button shared across auth + onboarding flows.
struct HMPrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(title)
                }
            }
            .primaryButton()
        }
        .disabled(isLoading)
    }
}
