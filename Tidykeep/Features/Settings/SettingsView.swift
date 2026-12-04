import Observation
import SwiftUI

/// Settings: permission status, data kept on the device, and about (DESIGN_SYSTEM §9).
/// Everything here is local; there is nothing to sign in to and nothing to sync.
@Observable
final class SettingsViewModel {
    private let scanStore: ScanStore
    let settings: SettingsStore
    private(set) var cacheCleared = false

    init(scanStore: ScanStore, settings: SettingsStore) {
        self.scanStore = scanStore
        self.settings = settings
    }

    var photos: PermissionState { scanStore.photosPermission }
    var contacts: PermissionState { scanStore.contactsPermission }
    var calendar: PermissionState { scanStore.calendarPermission }

    var version: String {
        let short = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "\(short) (\(build))"
    }

    /// First request goes through the system prompt; after that only Settings can change it.
    func request(_ kind: CleanupCategory) async {
        switch kind {
        case .contacts where contacts == .notDetermined:
            await scanStore.requestContacts(); scanStore.scan()
        case .calendar where calendar == .notDetermined:
            await scanStore.requestCalendar(); scanStore.scan()
        case .similar, .screenshots, .blurry, .videos:
            if photos == .notDetermined { await scanStore.requestPhotos(); scanStore.scan() } else { SystemActions.openSettings() }
        default:
            SystemActions.openSettings()
        }
    }

    /// Deletes the on-device feature cache; the next scan recomputes everything.
    func clearCache() {
        try? FileManager.default.removeItem(at: ScanCache.defaultURL)
        cacheCleared = true
        Log.ui.debug("Scan cache cleared from Settings")
    }

    func resetFreedTotal() { settings.resetFreedTotal() }

    func replayOnboarding() { settings.hasCompletedOnboarding = false }
}

struct SettingsView: View {
    @State private var vm: SettingsViewModel
    @State private var confirmCache = false
    @State private var confirmReset = false

    init(env: AppEnvironment) {
        _vm = State(initialValue: SettingsViewModel(scanStore: env.scanStore, settings: env.settings))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.l) {
                section(Text("Access")) {
                    permissionRow(symbol: "photo.on.rectangle", tint: Color.tidykeep.catSimilar, title: Text("Photos"), state: vm.photos) {
                        Task { await vm.request(.similar) }
                    }
                    Divider().overlay(Color.tidykeep.hairline).padding(.leading, 36 + Spacing.s)
                    permissionRow(symbol: "person.2", tint: Color.tidykeep.catContacts, title: Text("Contacts"), state: vm.contacts) {
                        Task { await vm.request(.contacts) }
                    }
                    Divider().overlay(Color.tidykeep.hairline).padding(.leading, 36 + Spacing.s)
                    permissionRow(symbol: "calendar", tint: Color.tidykeep.catCalendar, title: Text("Calendar"), state: vm.calendar) {
                        Task { await vm.request(.calendar) }
                    }
                }
                HintRow("lock.shield", Text("Tidykeep reads these on your iPhone only. Nothing is uploaded, and nothing is removed until you confirm on Review."))

                section(Text("Data on this iPhone")) {
                    actionRow(symbol: "internaldrive", tint: Color.tidykeep.catVault, title: Text("Clear saved scan data"),
                              subtitle: Text(vm.cacheCleared ? "Cleared. The next scan will take longer." : "Photo features kept so rescans take seconds. Safe to clear.")) {
                        confirmCache = true
                    }
                    Divider().overlay(Color.tidykeep.hairline).padding(.leading, 36 + Spacing.s)
                    actionRow(symbol: "leaf", tint: Color.tidykeep.success, title: Text("Reset freed total"),
                              subtitle: Text("Currently \(ByteFormatter.string(vm.settings.lifetimeBytesFreed))")) {
                        confirmReset = true
                    }
                    Divider().overlay(Color.tidykeep.hairline).padding(.leading, 36 + Spacing.s)
                    actionRow(symbol: "sparkles.rectangle.stack", tint: Color.tidykeep.accent, title: Text("Show the welcome again"),
                              subtitle: Text("Replays the welcome and access pages.")) {
                        vm.replayOnboarding()
                    }
                }

                section(Text("Backups")) {
                    BackupsSection()
                }
                HintRow("clock.arrow.circlepath", Text("Saved before any contact or calendar change. Open one in Contacts or Calendar to bring things back. Backups older than 90 days are deleted."))

                section(Text("About")) {
                    infoRow(title: Text("Version"), value: Text(vm.version))
                    Divider().overlay(Color.tidykeep.hairline)
                    diagnosticsRow
                    Divider().overlay(Color.tidykeep.hairline)
                    infoRow(title: Text("Made by"), value: Text("Shalinth Adithyan"))
                    Divider().overlay(Color.tidykeep.hairline)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text("Privacy").font(Font.tidykeep.headline).foregroundStyle(Color.tidykeep.inkPrimary)
                        Text("Tidykeep has no account, no analytics and no network access. Photos, contacts and events are read on this iPhone, and Tidykeep never sends them anywhere. Contacts and calendar changes are backed up to a file you can share before anything is changed.")
                            .font(Font.tidykeep.caption)
                            .foregroundStyle(Color.tidykeep.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.vertical, Spacing.xs)
                    Divider().overlay(Color.tidykeep.hairline)
                    // App Review 5.1.1(i): the policy must be reachable inside the app. These open
                    // in Safari; Tidykeep itself still makes no network requests.
                    linkRow(Text("Privacy policy"), "https://shalinth-adith.github.io/Tidykeep/privacy")
                    Divider().overlay(Color.tidykeep.hairline)
                    linkRow(Text("Support"), "https://shalinth-adith.github.io/Tidykeep/support")
                }
            }
            .padding(.horizontal, Spacing.m)
            .padding(.vertical, Spacing.s)
            .padding(.bottom, Spacing.xxl)
        }
        .tidykeepBackground()
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Clear the scan cache?", isPresented: $confirmCache, titleVisibility: .visible) {
            Button("Clear cache") { vm.clearCache() }
        } message: {
            Text("Nothing in your library changes. The next scan recomputes photo features, so it takes as long as the first one did.")
        }
        .confirmationDialog("Reset the freed total?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Reset to zero", role: .destructive) { vm.resetFreedTotal() }
        }
    }

    @ViewBuilder private func linkRow(_ title: Text, _ address: String) -> some View {
        if let url = URL(string: address) {
            Link(destination: url) {
                HStack {
                    title.font(Font.tidykeep.body).foregroundStyle(Color.tidykeep.inkPrimary)
                    Spacer()
                    Image(systemName: "arrow.up.right").font(Font.tidykeep.caption.weight(.bold)).foregroundStyle(Color.tidykeep.accent)
                }
                .frame(minHeight: Layout.minTouchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Crash and performance reports the system handed us, if the user shares analytics
    /// with developers in iOS Settings. Attach the newest to a bug report; nothing is sent.
    @ViewBuilder private var diagnosticsRow: some View {
        let reports = DiagnosticsService.reports()
        if let latest = reports.first {
            ShareLink(item: latest) {
                HStack {
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Diagnostics").font(Font.tidykeep.body).foregroundStyle(Color.tidykeep.inkPrimary)
                        Text("^[\(reports.count) report](inflect: true) kept on this iPhone. Share the latest with a bug report.")
                            .font(Font.tidykeep.caption).foregroundStyle(Color.tidykeep.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
                    }
                    Spacer()
                    Image(systemName: "square.and.arrow.up").font(Font.tidykeep.caption.weight(.bold)).foregroundStyle(Color.tidykeep.accent)
                }
                .padding(.vertical, Spacing.s)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            infoRow(title: Text("Diagnostics"), value: Text("No reports"))
        }
    }

    private func section<Content: View>(_ title: Text, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            title.font(Font.tidykeep.title).foregroundStyle(Color.tidykeep.inkPrimary).accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) { content() }.card(padding: Spacing.m)
        }
    }

    private func permissionRow(symbol: String, tint: Color, title: Text, state: PermissionState, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.s) {
                Image(systemName: symbol).font(.headline.weight(.semibold)).foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(TidykeepGradient.tile(tint), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    title.font(Font.tidykeep.headline).foregroundStyle(Color.tidykeep.inkPrimary)
                    Text(label(for: state)).font(Font.tidykeep.caption).foregroundStyle(color(for: state))
                }
                Spacer(minLength: Spacing.s)
                Text(state.canRead && state != .limited ? "" : (state == .notDetermined ? "Continue" : "Change"))
                    .font(Font.tidykeep.caption.weight(.semibold))
                    .foregroundStyle(Color.tidykeep.accent)
                Image(systemName: "chevron.right").font(Font.tidykeep.caption.weight(.bold)).foregroundStyle(Color.tidykeep.inkTertiary)
            }
            .padding(.vertical, Spacing.s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func actionRow(symbol: String, tint: Color, title: Text, subtitle: Text, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.s) {
                Image(systemName: symbol).font(.headline.weight(.semibold)).foregroundStyle(tint)
                    .frame(width: 36, height: 36)
                    .background(tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 1) {
                    title.font(Font.tidykeep.headline).foregroundStyle(Color.tidykeep.inkPrimary)
                    subtitle.font(Font.tidykeep.caption).foregroundStyle(Color.tidykeep.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true).multilineTextAlignment(.leading)
                }
                Spacer(minLength: Spacing.s)
                Image(systemName: "chevron.right").font(Font.tidykeep.caption.weight(.bold)).foregroundStyle(Color.tidykeep.inkTertiary)
            }
            .padding(.vertical, Spacing.s)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    private func infoRow(title: Text, value: Text) -> some View {
        HStack {
            title.font(Font.tidykeep.body).foregroundStyle(Color.tidykeep.inkPrimary)
            Spacer()
            value.font(Font.tidykeep.caption).foregroundStyle(Color.tidykeep.inkSecondary).multilineTextAlignment(.trailing)
        }
        .padding(.vertical, Spacing.s)
        .accessibilityElement(children: .combine)
    }

    private func label(for state: PermissionState) -> LocalizedStringResource {
        switch state {
        case .authorized: "Allowed"
        case .limited: "Limited to selected photos"
        case .notDetermined: "Not asked yet"
        case .denied: "Not allowed"
        case .restricted: "Restricted on this iPhone"
        }
    }

    private func color(for state: PermissionState) -> Color {
        switch state {
        case .authorized: Color.tidykeep.success
        case .limited, .notDetermined: Color.tidykeep.warning
        case .denied, .restricted: Color.tidykeep.inkSecondary
        }
    }
}


