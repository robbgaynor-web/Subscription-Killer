// ============================================================================
// WBIMarketing.swift
// Universal WBI Marketing Widget - Drop into any WBI app
// ============================================================================
//
// USAGE:
// 1. Add this file to your Xcode project
// 2. Set WBIMarketing.currentAppId = "yourappid" in your App init
// 3. Add WBIMarketingSection() to your Settings view
// 4. (Optional) Add WBIAdBannerView() for dynamic ad banner
//
// ============================================================================

import SwiftUI
import StoreKit

// ============================================================================
// MARK: - CONFIGURATION & DATA
// ============================================================================

struct WBIMarketing {
    /// Set this to your app's ID (must match an id in the apps array)
    static var currentAppId: String = "subscriptionkiller"

    /// URL for fetching apps list
    static let appsJsonURL = "https://vibinlabs.com/wbi/apps.json"

    /// Fallback apps if network fails
    static let fallbackApps: [WBIAppInfo] = [
        WBIAppInfo(
            id: "wackyweather",
            name: "Wacky Weather",
            tagline: "Weather with personality",
            appStoreId: "6504699596",
            iconName: "sun.max.fill",
            iconColor: "#FFD700"
        ),
        WBIAppInfo(
            id: "subscriptionkiller",
            name: "Subscription Killer",
            tagline: "Kill unwanted subscriptions",
            appStoreId: "6757887060",
            iconName: "xmark.circle.fill",
            iconColor: "#E74C3C"
        ),
        WBIAppInfo(
            id: "mynextshow",
            name: "My Next Show",
            tagline: "Track your favorite TV shows",
            appStoreId: "0000000000",
            iconName: "tv.fill",
            iconColor: "#00C853"
        ),
        WBIAppInfo(
            id: "sportspage",
            name: "Sports Page",
            tagline: "Your daily sports schedule",
            appStoreId: "0000000000",
            iconName: "newspaper.fill",
            iconColor: "#C41E3A"
        )
    ]

    /// Fetch apps from remote JSON
    static func fetchApps() async -> WBIMarketingData {
        guard let url = URL(string: appsJsonURL) else {
            return WBIMarketingData(version: 1, dynamicMessage: "", apps: fallbackApps)
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(WBIMarketingResponse.self, from: data)

            let apps = decoded.apps.map { app in
                WBIAppInfo(
                    id: app.id,
                    name: app.name,
                    tagline: app.tagline,
                    appStoreId: app.appStoreId,
                    iconName: app.iconName,
                    iconColor: app.iconColor
                )
            }

            return WBIMarketingData(
                version: decoded.version,
                dynamicMessage: decoded.dynamicMessage ?? "",
                apps: apps
            )
        } catch {
            print("WBIMarketing: Failed to fetch apps - \(error.localizedDescription)")
            return WBIMarketingData(version: 1, dynamicMessage: "", apps: fallbackApps)
        }
    }

    /// Get apps excluding the current app
    static func getOtherApps(from data: WBIMarketingData) -> [WBIAppInfo] {
        data.apps.filter { $0.id != currentAppId }
    }
}

// JSON response structure
struct WBIMarketingResponse: Codable {
    let version: Int
    let dynamicMessage: String?
    let apps: [WBIAppResponse]
}

struct WBIAppResponse: Codable {
    let id: String
    let name: String
    let tagline: String
    let appStoreId: String
    let iconName: String
    let iconColor: String
}

// Marketing data structure
struct WBIMarketingData {
    let version: Int
    let dynamicMessage: String
    let apps: [WBIAppInfo]
}

struct WBIAppInfo: Identifiable {
    let id: String
    let name: String
    let tagline: String
    let appStoreId: String
    let iconName: String
    let iconColor: String

    var iconColorValue: Color {
        Color(hex: iconColor)
    }
}

// ============================================================================
// MARK: - APP LIST MODAL
// ============================================================================

struct WBIAppListView: View {
    @Environment(\.dismiss) var dismiss
    @State private var selectedAppStoreId: String?
    @State private var marketingData: WBIMarketingData?
    @State private var isLoading = true

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let data = marketingData {
                    let apps = WBIMarketing.getOtherApps(from: data)

                    if apps.isEmpty {
                        Text("No other apps available")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        List {
                            // Dynamic message if available
                            if !data.dynamicMessage.isEmpty {
                                Section {
                                    Text(data.dynamicMessage)
                                        .font(.system(size: 14))
                                        .foregroundColor(.secondary)
                                }
                            }

                            Section {
                                ForEach(apps) { app in
                                    Button(action: {
                                        selectedAppStoreId = app.appStoreId
                                    }) {
                                        HStack(spacing: 14) {
                                            // App Icon
                                            ZStack {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(app.iconColorValue.gradient)
                                                    .frame(width: 50, height: 50)

                                                Image(systemName: app.iconName)
                                                    .font(.system(size: 24))
                                                    .foregroundColor(.white)
                                            }

                                            // App Info
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(app.name)
                                                    .font(.system(size: 17, weight: .semibold))
                                                    .foregroundColor(.primary)

                                                Text(app.tagline)
                                                    .font(.system(size: 14))
                                                    .foregroundColor(.secondary)
                                            }

                                            Spacer()

                                            // Get Button
                                            Text("GET")
                                                .font(.system(size: 14, weight: .bold))
                                                .foregroundColor(Color(hex: "3D8FEB"))
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 6)
                                                .background(Color(hex: "3D8FEB").opacity(0.15))
                                                .cornerRadius(15)
                                        }
                                        .padding(.vertical, 6)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("More from WBI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .fullScreenCover(item: Binding(
                get: { selectedAppStoreId.map { WBIAppStoreItem(id: $0) } },
                set: { selectedAppStoreId = $0?.id }
            )) { item in
                WBIAppStoreProductView(appStoreId: item.id)
            }
            .task {
                isLoading = true
                marketingData = await WBIMarketing.fetchApps()
                isLoading = false
            }
        }
    }
}

// Helper for fullScreenCover item binding
struct WBIAppStoreItem: Identifiable {
    let id: String
}

// ============================================================================
// MARK: - APP STORE PRODUCT VIEW
// ============================================================================

struct WBIAppStoreProductView: UIViewControllerRepresentable {
    let appStoreId: String
    @Environment(\.dismiss) var dismiss

    func makeUIViewController(context: Context) -> UIViewController {
        let hostVC = WBIAppStoreHostController()
        hostVC.appStoreId = appStoreId
        hostVC.onDismiss = { dismiss() }
        return hostVC
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

class WBIAppStoreHostController: UIViewController, SKStoreProductViewControllerDelegate {
    var appStoreId: String = ""
    var onDismiss: (() -> Void)?
    private var storeVC: SKStoreProductViewController?

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        // Only present once
        guard storeVC == nil else { return }

        let vc = SKStoreProductViewController()
        vc.delegate = self
        storeVC = vc

        vc.loadProduct(withParameters: [
            SKStoreProductParameterITunesItemIdentifier: NSNumber(value: Int(appStoreId) ?? 0)
        ]) { [weak self] success, error in
            if !success {
                print("WBIMarketing: Failed to load App Store product - \(error?.localizedDescription ?? "unknown")")
                DispatchQueue.main.async {
                    self?.onDismiss?()
                }
            }
        }

        present(vc, animated: true)
    }

    func productViewControllerDidFinish(_ viewController: SKStoreProductViewController) {
        viewController.dismiss(animated: true) { [weak self] in
            self?.onDismiss?()
        }
    }
}

// ============================================================================
// MARK: - DYNAMIC AD BANNER SYSTEM (Optional - not used by default)
// ============================================================================

// Ad banner reuses the same apps.json data - just uses tagline as promo text
// This way you only need to maintain one JSON file

extension WBIMarketing {
    /// Fetch ads from the same apps.json (reuses existing data)
    static func fetchAdsFromApps() async -> [WBIAppInfo] {
        let data = await fetchApps()
        let apps = getOtherApps(from: data)
        return apps
    }
}

// ============================================================================
// MARK: - AD BANNER VIEW (Optional - add to your main view if desired)
// ============================================================================

struct WBIAdBannerView: View {
    @State private var marketingData: WBIMarketingData?
    @State private var currentAdIndex: Int = 0
    @State private var selectedAppStoreId: String?
    @State private var timer: Timer?

    private let rotationInterval: TimeInterval = 5.0
    private let adBackgroundColor = Color(red: 45/255, green: 110/255, blue: 85/255).opacity(0.90)

    var body: some View {
        Group {
            if let data = marketingData {
                let apps = WBIMarketing.getOtherApps(from: data)
                if !apps.isEmpty {
                    adBannerContent(apps: apps)
                }
            } else {
                Color.clear.frame(height: 44)
            }
        }
        .task {
            marketingData = await WBIMarketing.fetchApps()
            startTimer()
        }
        .onDisappear {
            timer?.invalidate()
        }
        .fullScreenCover(item: Binding(
            get: { selectedAppStoreId.map { WBIAppStoreItem(id: $0) } },
            set: { selectedAppStoreId = $0?.id }
        )) { item in
            WBIAppStoreProductView(appStoreId: item.id)
        }
    }

    @ViewBuilder
    private func adBannerContent(apps: [WBIAppInfo]) -> some View {
        let app = apps[currentAdIndex % apps.count]

        Button(action: {
            selectedAppStoreId = app.appStoreId
        }) {
            HStack(spacing: 10) {
                // App Icon
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(app.iconColorValue.gradient)
                        .frame(width: 32, height: 32)

                    Image(systemName: app.iconName)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                }

                // Ad content
                VStack(alignment: .leading, spacing: 1) {
                    Text(app.name.uppercased())
                        .font(.system(size: 11, weight: .bold, design: .serif))
                        .foregroundColor(.white)

                    Text(app.tagline)
                        .font(.system(size: 10, weight: .regular, design: .serif))
                        .foregroundColor(.white.opacity(0.7))
                        .lineLimit(1)
                }

                Spacer()

                // GET button
                Text("GET")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color(red: 255/255, green: 149/255, blue: 0/255))
                    .cornerRadius(4)

                // Page indicators
                if apps.count > 1 {
                    HStack(spacing: 3) {
                        ForEach(0..<apps.count, id: \.self) { index in
                            Circle()
                                .fill(index == currentAdIndex % apps.count ? Color.white : Color.white.opacity(0.3))
                                .frame(width: 4, height: 4)
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(adBackgroundColor)
        }
        .buttonStyle(.plain)
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: rotationInterval, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                currentAdIndex += 1
            }
        }
    }
}

// ============================================================================
// MARK: - WBI SETTINGS BUTTONS (For Subscription Killer dark theme)
// ============================================================================

struct WBISettingsButtons: View {
    @Binding var showMoreApps: Bool

    var body: some View {
        VStack(spacing: 12) {
            rateButton
            moreAppsButton
        }
    }

    private var rateButton: some View {
        Button(action: {
            if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                SKStoreReviewController.requestReview(in: scene)
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: "star.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.yellow)
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Rate This App")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    Text("Help us with a review!")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(Color.black.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    private var moreAppsButton: some View {
        Button(action: { showMoreApps = true }) {
            HStack(spacing: 12) {
                Image(systemName: "square.grid.2x2.fill")
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "3D8FEB"))
                    .frame(width: 32)

                VStack(alignment: .leading, spacing: 2) {
                    Text("More Apps from WBI")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                    Text("Check out our other apps")
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gray)
            }
            .padding(12)
            .background(Color.black.opacity(0.3))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

// ============================================================================
// MARK: - COLOR HEX EXTENSION
// ============================================================================

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
