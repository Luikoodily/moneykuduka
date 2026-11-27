import LedgerDesign
import SwiftUI

public struct DailyHomeView: View {
    @State private var model = DailyHomeModel()

    public init() {}

    public var body: some View {
        NavigationStack {
            ContentUnavailableView {
                Text(model.emptyTitle)
                    .font(.title2)
            }
            .frame(minHeight: LedgerMetrics.minimumHitTarget)
            .navigationTitle(model.title)
            .accessibilityElement(children: .combine)
        }
    }
}
