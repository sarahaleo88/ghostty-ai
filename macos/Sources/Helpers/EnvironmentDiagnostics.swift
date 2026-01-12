import Foundation
import Darwin

/// Returns true if the process is running under Rosetta 2 translation.
func isRunningUnderRosetta() -> Bool {
    #if os(macOS)
    var translated: Int32 = 0
    var size = MemoryLayout<Int32>.size
    let result = sysctlbyname("sysctl.proc_translated", &translated, &size, nil, 0)
    return result == 0 && translated == 1
    #else
    return false
    #endif
}

/// Returns true if the current macOS version meets the minimum requirement.
func isSupportedMacOSVersion(minimumMajor: Int = 14) -> Bool {
    #if os(macOS)
    let version = ProcessInfo.processInfo.operatingSystemVersion
    return version.majorVersion >= minimumMajor
    #else
    return true
    #endif
}

/// Returns the current macOS version as a human-readable string.
func macOSVersionString() -> String {
    let version = ProcessInfo.processInfo.operatingSystemVersion
    return "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
}
