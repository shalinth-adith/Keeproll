import Observation
import SwiftUI

/// Onboarding page 2: what Tidykeep asks for and why. One button, "Continue", walks
/// through the three system prompts in order. Apple's guidelines for screens shown before
/// a system prompt allow a single button that opens it: never "Allow", never a way to skip
/// (HIG › Privacy). Declining a prompt still enters the app (FR-PERM-1…3).
@Observable
final class AccessSetupViewModel {
    enum Item: CaseIterable, Identifiable {
        case photos, contacts, calendar
        var id: Self { self }
    }

    private let scanStore: ScanStore
    private(set) var requesting: Item?

    init(scanStore: ScanStore) { self.scanStore = scanStore }

    func state(_ item: Item) -> PermissionState {
        switch item {
        case .photos: scanStore.photosPermission
        case .contacts: scanStore.contactsPermission
        case .calendar: scanStore.calendarPermission
        }
    }

    /// Every prompt has been answered one way or another.
    var allDecided: Bool { Item.allCases.allSatisfy { state($0) != .notDetermined } }

    func request(_ item: Item) async {
        guard state(item) == .notDetermined else { SystemActions.openSettings(); return }
        requesting = item
        switch item {
        case .photos: await scanStore.requestPhotos()
        case .contacts: await scanStore.requestContacts()
        case .calendar: await scanStore.requestCalendar()
        }
        requesting = nil
    }

    /// Photos first (it matters most), then contacts, then calendar. Skips decided ones.
    func requestAll() async {
        for item in Item.allCases where state(item) == .notDetermined {
            await request(item)
        }
    }
}

struct AccessSetupPage: View {
    @State private var vm: AccessSetupViewModel
    /// Height the page has to work with, measured, so small phones can drop the
    /// illustration. (`ViewThatFits` crashed here: iOS 26 measures its variants on a
    /// background renderer during the page transition.)
    @State private var available: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Height the illustration, text and rows need together, without the pinned button.
    private static let heroMinHeight: CGFloat = 620
    let onFinish: () -> Void

    init(scanStore: ScanStore, onFinish: @escaping () -> Void) {
        _vm = State(initialValue: AccessSetupViewModel(scanStore: scanStore))
        self.onFinish = onFinish
    }

    var body: some View {
        // Small phones drop the illustration; very large text scrolls (QA L1). The scroll
        // view only moves when the content is taller than the screen.
        let showsHero = available >= Self.heroMinHeight && !typeSize.isAccessibilitySize
        // The button sits outside the scroll view, so no phone or text size can cut it off.
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                content(showsHero: showsHero)
                    .frame(minHeight: available)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { available = $0 }
            footer
        }
        .animation(Motion.standard, value: vm.allDecided)
    }

    @ViewBuilder private var footer: some View {
        Group {
            if vm.allDecided {
                PrimaryButton(title: "Start using Tidykeep", systemImage: "arrow.right", action: onFinish)
            } else {
                PrimaryButton(title: "Continue", isLoading: vm.requesting != nil) {
                    Task { await vm.requestAll() }
                }
            }
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.vertical, Spacing.s)
    }

    private func content(showsHero: Bool) -> some View {
        VStack(spacing: showsHero ? Spacing.xl : Spacing.l) {
            Spacer(minLength: 0)
            if showsHero { OnboardingHero.Access() }
            VStack(spacing: Spacing.xs) {
                Text("Set up access")
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundStyle(Color.tidykeep.inkPrimary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Tidykeep reads these on your iPhone only. Nothing is uploaded, and nothing is removed until you confirm on Review.")
                    .font(Font.tidykeep.body)
                    .foregroundStyle(Color.tidykeep.inkSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            VStack(spacing: 0) {
                ForEach(Array(AccessSetupViewModel.Item.allCases.enumerated()), id: \.element) { index, item in
                    row(item)
                    if index < AccessSetupViewModel.Item.allCases.count - 1 {
                        Divider().overlay(Color.tidykeep.hairline).padding(.leading, 36 + Spacing.s)
                    }
                }
            }
            .card()
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.xl)
    }

    private func row(_ item: AccessSetupViewModel.Item) -> some View {
        let state = vm.state(item)
        return HStack(spacing: Spacing.s) {
            Image(systemName: symbol(item))
                .font(.headline.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(TidykeepGradient.tile(tint(item)), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title(item)).font(Font.tidykeep.headline).foregroundStyle(Color.tidykeep.inkPrimary)
                Text(reason(item)).font(Font.tidykeep.caption).foregroundStyle(Color.tidykeep.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: Spacing.s)
            trailing(item, state)
        }
        .padding(.vertical, Spacing.s)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func trailing(_ item: AccessSetupViewModel.Item, _ state: PermissionState) -> some View {
        if vm.requesting == item {
            ProgressView().controlSize(.small)
        } else if state.canRead {
            Image(systemName: "checkmark.circle.fill")
                .font(.title3)
                .foregroundStyle(Color.tidykeep.success)
                .accessibilityLabel(Text("Allowed"))
        } else if state == .notDetermined {
            EmptyView() // "Continue" asks for all three in turn.
        } else {
            Button("Settings") { SystemActions.openSettings() }
                .font(Font.tidykeep.caption.weight(.semibold))
                .foregroundStyle(Color.tidykeep.inkSecondary)
                .buttonStyle(.plain)
        }
    }

    private func symbol(_ item: AccessSetupViewModel.Item) -> String {
        switch item { case .photos: "photo.on.rectangle"; case .contacts: "person.2"; case .calendar: "calendar" }
    }
    private func tint(_ item: AccessSetupViewModel.Item) -> Color {
        switch item { case .photos: Color.tidykeep.catSimilar; case .contacts: Color.tidykeep.catContacts; case .calendar: Color.tidykeep.catCalendar }
    }
    private func title(_ item: AccessSetupViewModel.Item) -> LocalizedStringResource {
        switch item { case .photos: "Photos"; case .contacts: "Contacts"; case .calendar: "Calendar" }
    }
    private func reason(_ item: AccessSetupViewModel.Item) -> LocalizedStringResource {
        switch item {
        case .photos: "Similar shots, screenshots, blurry photos and large videos"
        case .contacts: "The same person saved more than once"
        case .calendar: "Duplicate events and events over a year old"
        }
    }
}
