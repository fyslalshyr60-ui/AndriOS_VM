import Foundation

enum TargetDeviceProfile: String, CaseIterable, Identifiable {
    case a14MinSixGB = "A14 (6GB RAM+)"
    case customARM64 = "Standard ARM64"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .a14MinSixGB:
            return "Starts at A14 with 6 GB device RAM • VM RAM capped at 1–4 GiB"
        case .customARM64:
            return "General ARM64 Android profile • VM RAM capped at 1–4 GiB"
        }
    }
}

enum AndroidOSVersion: String, CaseIterable, Identifiable {
    case lineage21 = "LineageOS 21 (Android 14)"
    case android14 = "Android 14 (ARM64)"
    case android15 = "Android 15 (ARM64)"

    var id: String { rawValue }
}

enum GraphicsRenderer: String, CaseIterable, Identifiable {
    case vulkan = "Vulkan"
    case opengl = "OpenGL ES"
    case software = "SwiftShader"

    var id: String { rawValue }
}

struct ResolutionPreset: Identifiable {
    let id = UUID()
    let title: String
    let width: Int
    let height: Int
    let dpi: Int
}

struct AndriOSConfig: Equatable {
    var profile: TargetDeviceProfile = .a14MinSixGB
    var osVersion: AndroidOSVersion = .lineage21
    var ramGiB: Int = 4
    var vCPUs: Int = 4
    var width: Int = 1080
    var height: Int = 1920
    var dpi: Int = 420
    var refreshRateHz: Int = 120
    var renderer: GraphicsRenderer = .vulkan
    var jitEnabled: Bool = true
    var audioEnabled: Bool = true
    var networkEnabled: Bool = true
    var preinstalledLineage21: Bool = true
    var recoveryModeEnabled: Bool = false
    var recoverySupports120Hz: Bool = true

    static let allowedRAM = [1, 2, 3, 4]
    static let allowedCPUs = [2, 4, 6]
    static let allowedRefreshRates = [60, 90, 120]

    static let presets: [ResolutionPreset] = [
        ResolutionPreset(title: "FHD+", width: 1080, height: 1920, dpi: 420),
        ResolutionPreset(title: "HD+", width: 720, height: 1600, dpi: 320),
        ResolutionPreset(title: "Gaming 900p", width: 900, height: 1600, dpi: 360)
    ]

    var effectiveRefreshRate: Int {
        if recoveryModeEnabled && recoverySupports120Hz {
            return 120
        }
        return refreshRateHz
    }

    var bootSummaryLine: String {
        let modeLabel = recoveryModeEnabled
            ? "Recovery Mode (\(effectiveRefreshRate)Hz)"
            : osVersion.rawValue
        return "Booting \(modeLabel) @ \(effectiveRefreshRate)Hz [\(ramGiB)GiB RAM, \(vCPUs) vCPUs, \(renderer.rawValue), JIT: \(jitEnabled ? "ON" : "OFF")]..."
    }
}
