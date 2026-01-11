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
