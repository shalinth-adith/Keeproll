import SwiftUI

/// First launch after an update: what changed, one card, one button.
struct WhatsNewSheet: View {
    let items: [WhatsNewItem]
    let onDone: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.l) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text("What's new")
                            .font(.system(.largeTitle, design: .rounded, weight: .bold))
                            .foregroundStyle(Color.tidykeep.inkPrimary)
                        Text("Tidykeep \(WhatsNew.currentVersion)")
                            .font(Font.tidykeep.caption)
                            .foregroundStyle(Color.tidykeep.inkSecondary)
                    }
                    VStack(spacing: 0) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            HStack(alignment: .top, spacing: Spacing.s) {
                                Image(systemName: item.symbol)
                                    .font(Font.tidykeep.headline)
                                    .foregroundStyle(Color.tidykeep.accent)
                                    .frame(width: 36, height: 36)
                                    .background(Color.tidykeep.accentSoft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    .accessibilityHidden(true)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title).font(Font.tidykeep.headline).foregroundStyle(Color.tidykeep.inkPrimary)
                                    Text(item.detail).font(Font.tidykeep.caption).foregroundStyle(Color.tidykeep.inkSecondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .padding(.vertical, Spacing.s)
                            if index < items.count - 1 { Divider().overlay(Color.tidykeep.hairline).padding(.leading, 36 + Spacing.s) }
                        }
                    }
                    .card(padding: Spacing.m)
                }
                .padding(Spacing.m)
            }
            .tidykeepBackground()
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Continue", action: onDone)
                    .padding(.horizontal, Spacing.m)
                    .padding(.bottom, Spacing.xs)
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
