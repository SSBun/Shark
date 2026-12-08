//
//  SettingsView.swift
//  Shark
//
//  Created by caishilin on 2025/11/12.
//

import SwiftUI
import AppKit

private enum SettingsTab: String, CaseIterable, Identifiable {
    case general = "General"
    case folders = "Folders"
    case terminal = "Terminal"
    case about = "About"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .general: return "gearshape"
        case .folders: return "folder.badge.plus"
        case .terminal: return "terminal"
        case .about: return "info.circle"
        }
    }
}

struct SettingsView: View {
    @State private var selectedTab: SettingsTab = .general
    @State private var settingsFolderPath = ""
    @State private var componentsSearchPaths: [String] = []
    @State private var selectedLocationType: LocationType = .default
    @State private var authorizedFolders: [String] = []
    @State private var selectedTerminalApp: TerminalApp = .systemDefault
    @StateObject private var updateManager = UpdateManager.shared
    private let settingsManager = SettingsManager.shared

    enum LocationType: String, CaseIterable {
        case `default` = "Default"
        case custom = "Custom"
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            generalTabContent
                .tabItem { Label("General", systemImage: SettingsTab.general.icon) }
                .tag(SettingsTab.general)

            foldersTabContent
                .tabItem { Label("Folders", systemImage: SettingsTab.folders.icon) }
                .tag(SettingsTab.folders)

            terminalTabContent
                .tabItem { Label("Terminal", systemImage: SettingsTab.terminal.icon) }
                .tag(SettingsTab.terminal)

            aboutTabContent
                .tabItem { Label("About", systemImage: SettingsTab.about.icon) }
                .tag(SettingsTab.about)
        }
        .frame(width: 600, height: 500)
        .onAppear {
            settingsFolderPath = settingsManager.settingsFolderPath
            componentsSearchPaths = settingsManager.componentsSearchPaths
            authorizedFolders = settingsManager.authorizedFolders
            selectedTerminalApp = settingsManager.defaultTerminalApp
            selectedLocationType = settingsFolderPath == settingsManager.defaultSettingsFolderPath ? .default : .custom
        }
        .onChange(of: selectedLocationType) { _, newValue in
            if newValue == .default {
                settingsFolderPath = settingsManager.defaultSettingsFolderPath
                settingsManager.settingsFolderPath = settingsFolderPath
                WorkspaceManager.shared.refreshWorkspaces()
            }
        }
        .onChange(of: settingsFolderPath) { _, newValue in
            settingsManager.settingsFolderPath = newValue
        }
        .onChange(of: selectedTerminalApp) { _, newValue in
            settingsManager.defaultTerminalApp = newValue
        }
    }

    private var generalTabContent: some View {
        Form {
            Section {
                Picker("Location", selection: $selectedLocationType) {
                    ForEach(LocationType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                LabeledContent("Folder") {
                    HStack {
                        pathLabel(displayPath)
                        if selectedLocationType == .custom {
                            Button("Change…", action: selectSettingsFolder)
                        }
                        Button("Show in Finder", systemImage: "arrow.right.circle", action: openFolderInFinder)
                            .labelStyle(.iconOnly)
                            .help("Show in Finder")
                    }
                }
            } header: {
                Text("Settings saving folder")
            } footer: {
                Text("Choose where your workspace configurations and app settings are stored.")
            }

            Section {
                ForEach(componentsSearchPaths, id: \.self) { path in
                    HStack {
                        pathLabel(path)
                        Spacer()
                        Button("Show in Finder", systemImage: "arrow.right.circle") {
                            NSWorkspace.shared.open(URL(fileURLWithPath: path))
                        }
                        .labelStyle(.iconOnly)
                        .help("Show in Finder")
                        Button("Remove Search Path", systemImage: "minus.circle") {
                            settingsManager.removeComponentsSearchPath(at: path)
                            componentsSearchPaths = settingsManager.componentsSearchPaths
                        }
                        .labelStyle(.iconOnly)
                        .help("Remove Search Path")
                    }
                }
                Button("Add Path…", systemImage: "plus", action: addComponentsSearchPath)
            } header: {
                Text("Components search paths")
            } footer: {
                Text("Specify directories where Shark should look for your reusable components.")
            }
        }
        .formStyle(.grouped)
    }

    private var foldersTabContent: some View {
        Form {
            Section {
                ForEach(authorizedFolders, id: \.self) { path in
                    HStack {
                        pathLabel(path)
                        Spacer()
                        Button("Remove Folder Access", systemImage: "minus.circle") {
                            settingsManager.removeAuthorizedFolder(at: path)
                            authorizedFolders = settingsManager.authorizedFolders
                        }
                        .labelStyle(.iconOnly)
                        .help("Remove Folder Access")
                    }
                }
                Button("Grant Access to New Folder…", systemImage: "folder.badge.plus", action: requestGlobalFolderAccess)
            } header: {
                Text("Folder access permissions")
            } footer: {
                Text("Grant Shark permission to access specific directories on your disk. This is required for sandboxed apps to read project files.")
            }
        }
        .formStyle(.grouped)
    }

    private var terminalTabContent: some View {
        Form {
            Section {
                Picker("Terminal App", selection: $selectedTerminalApp) {
                    ForEach(TerminalApp.allCases) { app in
                        Text(app.displayName + (app.isInstalled ? "" : " (Not Installed)"))
                            .tag(app)
                    }
                }
                Button("Select Custom Terminal App…", action: selectCustomTerminalApp)
            } header: {
                Text("Default terminal application")
            } footer: {
                Text("Choose the terminal application to use when opening folders in terminal.")
            }

            let installed = TerminalApp.allCases.filter { $0 != .systemDefault && $0.isInstalled }
            if !installed.isEmpty {
                Section("Detected applications") {
                    ForEach(installed) { app in
                        Label(app.displayName, systemImage: "terminal")
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private var aboutTabContent: some View {
        Form {
            Section("About") {
                Text("Shark helps you manage virtual workspaces and organize your projects.")
            }
            Section {
                LabeledContent("Current Version", value: "\(updateManager.currentVersion) (\(updateManager.buildNumber))")
                Button("Check for Updates", action: updateManager.checkForUpdates)
                    .disabled(!updateManager.canCheckForUpdates)
            } header: {
                Text("Updates")
            } footer: {
                Text("Updates are checked, downloaded, and installed securely by Sparkle.")
            }
        }
        .formStyle(.grouped)
    }

    private func pathLabel(_ path: String) -> some View {
        Text(path)
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .truncationMode(.middle)
            .textSelection(.enabled)
            .help(path)
    }

    private func requestGlobalFolderAccess() {
        guard let url = FileDialogHelper.selectFolder(
            title: "Grant Folder Access",
            message: "Select a folder that Shark should have permission to access."
        ) else { return }

        settingsManager.addAuthorizedFolder(url)
        authorizedFolders = settingsManager.authorizedFolders
    }

    private func addComponentsSearchPath() {
        guard let url = FileDialogHelper.selectFolder(
            title: "Select Components Search Path",
            message: "Choose a folder containing your components"
        ) else { return }

        settingsManager.addComponentsSearchPath(url)
        componentsSearchPaths = settingsManager.componentsSearchPaths
    }

    private var displayPath: String {
        if selectedLocationType == .default {
            return settingsManager.defaultSettingsFolderPath
        }
        return settingsFolderPath.isEmpty ? settingsManager.defaultSettingsFolderPath : settingsFolderPath
    }

    private func selectSettingsFolder() {
        guard let url = FileDialogHelper.selectFolder(
            title: "Select Settings Saving Folder",
            message: "Choose a folder where Shark will save your workspace files"
        ) else { return }

        do {
            let bookmarkData = try url.bookmarkData(
                options: .withSecurityScope,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            )
            UserDefaults.standard.set(bookmarkData, forKey: "settingsFolderBookmark")
            _ = url.startAccessingSecurityScopedResource()
        } catch {
            print("Failed to create security-scoped bookmark: \(error)")
        }

        settingsFolderPath = url.path
        selectedLocationType = .custom
        WorkspaceManager.shared.refreshWorkspaces()
    }

    private func openFolderInFinder() {
        NSWorkspace.shared.open(URL(fileURLWithPath: displayPath))
    }

    private func selectCustomTerminalApp() {
        guard let window = NSApp.mainWindow else { return }

        let dialog = NSOpenPanel()
        dialog.title = "Select Terminal Application"
        dialog.showsHiddenFiles = false
        dialog.allowsMultipleSelection = false
        dialog.canChooseDirectories = false
        dialog.canChooseFiles = true
        dialog.directoryURL = URL(fileURLWithPath: "/Applications")
        dialog.allowedFileTypes = ["app"]

        dialog.beginSheetModal(for: window) { result in
            guard result == .OK, let appURL = dialog.url else { return }
            guard let bundle = Bundle(url: appURL),
                  let bundleId = bundle.bundleIdentifier else {
                print("Could not get bundle identifier for selected app")
                return
            }

            UserDefaults.standard.set(appURL.path, forKey: "customTerminalAppPath")
            UserDefaults.standard.set(bundleId, forKey: "customTerminalAppBundleId")

            let alert = NSAlert()
            alert.messageText = "Terminal App Selected"
            alert.informativeText = "\(appURL.lastPathComponent) has been selected as your custom terminal app.\n\nYou can now right-click on any folder and select 'Open in Terminal' to use this app."
            alert.alertStyle = .informational
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
}

#Preview {
    SettingsView()
}
