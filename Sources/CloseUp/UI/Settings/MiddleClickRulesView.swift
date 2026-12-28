import AppKit
import CloseUpKit
import SwiftUI

/// The per-app middle-click actions (`OverlaySettings.middleClickRules`), shown as
/// a sheet from the General pane so the pane itself stays minimal for everyone who
/// never needs them.
struct MiddleClickRulesView: View {
    @Environment(AppState.self) private var appState
    @Environment(\.dismiss) private var dismiss

    @State private var choosingApps = false

    var body: some View {
        @Bindable var appState = appState

        VStack(spacing: 0) {
            HStack {
                Text(appState.loc("Middle-click actions by app"))
                    .font(DS.Font.windowTitle)
                Spacer()
                Button(appState.loc("Done")) { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
            .padding(DS.Spacing.xl)

            Divider()

            Form {
                Section {
                    ForEach($appState.overlaySettings.middleClickRules) { $rule in
                        MiddleClickRuleRow(rule: $rule) {
                            appState.overlaySettings.middleClickRules.removeAll { $0.id == rule.id }
                        }
                    }
                    Button(appState.loc("Add App…")) { choosingApps = true }
                } footer: {
                    Text(appState.loc("Other apps follow the “Middle-click to close” setting."))
                        .settingsFooter()
                }
            }
            .formStyle(.grouped)
            .overlayScrollers()
        }
        .frame(width: DS.Window.middleClickRulesWidth, height: DS.Window.middleClickRulesHeight)
        // The system open panel draws its own text in the system language, like
        // every other system panel; none of ours is mixed into it.
        .fileImporter(
            isPresented: $choosingApps, allowedContentTypes: [.application], allowsMultipleSelection: true
        ) { result in
            guard case .success(let urls) = result else { return }
            for bundleID in urls.compactMap({ Bundle(url: $0)?.bundleIdentifier }) {
                appState.overlaySettings.addMiddleClickRule(forBundleID: bundleID)
            }
        }
        .fileDialogDefaultDirectory(URL(filePath: "/Applications", directoryHint: .isDirectory))
    }
}

/// One app's row: its icon and name, the action picker, and a remove button.
private struct MiddleClickRuleRow: View {
    @Environment(AppState.self) private var appState
    @Binding var rule: MiddleClickRule
    let remove: () -> Void

    var body: some View {
        let app = RuleApp(bundleID: rule.bundleID)

        LabeledContent {
            HStack(spacing: DS.Spacing.sm) {
                Picker(app.name, selection: $rule.action) {
                    ForEach(
                        WindowAction.available(forBundleID: rule.bundleID, ownBundleID: Bundle.main.bundleIdentifier),
                        id: \.self
                    ) { action in
                        Text(appState.loc(action.titleKey)).tag(action)
                    }
                }
                .labelsHidden()
                .fixedSize()

                Button(action: remove) {
                    Label(appState.loc("Remove"), systemImage: "minus.circle")
                        .labelStyle(.iconOnly)
                }
                .buttonStyle(.borderless)
                .help(appState.loc("Remove"))
            }
        } label: {
            HStack(spacing: DS.Spacing.md) {
                Image(nsImage: app.icon)
                    .resizable()
                    .frame(width: DS.Size.rowIcon, height: DS.Size.rowIcon)
                Text(verbatim: app.name)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
        }
    }
}

/// How a rule's app is shown. Resolved from the bundle id each time instead of
/// being saved with the rule, so a moved or renamed app stays correct; an app that
/// is no longer installed shows its bundle id. The name is the one Finder shows.
struct RuleApp {
    let name: String
    private let url: URL?

    @MainActor
    var icon: NSImage {
        guard let url else { return NSWorkspace.shared.icon(for: .applicationBundle) }
        return NSWorkspace.shared.icon(forFile: url.path)
    }

    @MainActor
    init(bundleID: String) {
        url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID)
        guard let url else {
            name = bundleID
            return
        }
        let displayName = FileManager.default.displayName(atPath: url.path)
        name = displayName.hasSuffix(".app") ? String(displayName.dropLast(4)) : displayName
    }
}
