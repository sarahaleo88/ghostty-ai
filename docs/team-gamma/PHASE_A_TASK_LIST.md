# Team Gamma Phase A: Task List
## macOS Frontend & Integration

**Created:** 2026-01-11  
**Status:** Phase A (Task List Creation - NO COMPILATION)  
**Based on:** docs/TEAM_GAMMA_TASKS.md

---

## Task Status Legend

- `[ ] TODO` - Not started
- `[/] DOING` - In progress
- `[x] DONE` - Completed
- `[!] BLOCKED` - Blocked by prerequisites

---

# Wave 1 Tasks (Days 1-5)

## G1.1 Xcode Project Analysis

| Property | Value |
|----------|-------|
| **ID** | G1.1 |
| **Status** | `[x] DONE` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | None |
| **Deliverable** | `docs/team-gamma/W1_G1.1_Xcode_Project_Analysis.md` |

### Objective
Analyze Xcode project structure to understand architecture settings, build configurations, and prepare for arm64 lock-down.

### Files/Paths to Examine
- `macos/Ghostty.xcodeproj/project.pbxproj`
- `macos/Sources/**/*.swift`
- `macos/Ghostty-Info.plist`
- `macos/Ghostty.entitlements`

### Commands Allowed (Read-Only)
```bash
# View Xcode build settings (NO COMPILE)
xcodebuild -project macos/Ghostty.xcodeproj -scheme Ghostty -showBuildSettings

# Search for architecture-related code
rg "arch|x86_64|arm64" macos/Sources/ --type swift

# List project structure
ls -la macos/Ghostty.xcodeproj/
```

### Compile Steps
**No compilation in this task.**

---

## G1.2 Intel Code Inventory

| Property | Value |
|----------|-------|
| **ID** | G1.2 |
| **Status** | `[x] DONE` |
| **Estimated Time** | 1 hour |
| **Prerequisites** | G1.1 |
| **Deliverable** | `docs/team-gamma/W1_G1.2_Intel_Code_Inventory.md` |

### Objective
Identify and document all Intel-specific code paths in the Swift frontend.

### Files/Paths to Touch
- `macos/Sources/**/*.swift` (read-only search)

### Commands Allowed (Read-Only)
```bash
# Search for Intel/x86 specific code
rg "x86_64|intel|Intel|#if arch" macos/Sources/ --type swift
rg "ProcessInfo.*isTranslated" macos/Sources/ --type swift
rg "TARGET_CPU|TARGET_OS" macos/Sources/ --type swift
```

### Compile Steps
**No compilation in this task.**

---

## G1.3 Create C API Surface Document

| Property | Value |
|----------|-------|
| **ID** | G1.3 |
| **Status** | `[x] DONE` |
| **Estimated Time** | 3 hours |
| **Prerequisites** | None |
| **Deliverable** | `docs/C_API_SURFACE.md` |

### Objective
Create comprehensive documentation of all C API functions consumed by Swift frontend from `include/ghostty.h`.

### Files/Paths to Touch
- `include/ghostty.h` (read-only - FROZEN)
- `macos/Sources/**/*.swift` (search for ghostty_ calls)
- `docs/C_API_SURFACE.md` (create new)

### Commands Allowed (Read-Only)
```bash
# List all C API functions in header
rg "^[a-z].*ghostty_" include/ghostty.h

# Find Swift code consuming C API
rg "ghostty_" macos/Sources/ --type swift
```

### Compile Steps
**No compilation in this task.**

---

## G1.4 Lock Xcode Target to arm64

| Property | Value |
|----------|-------|
| **ID** | G1.4 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | A1.5 (Alpha build.zig hard-lock) |
| **Deliverable** | Modified `macos/Ghostty.xcodeproj/project.pbxproj` |

### Objective
Configure Xcode project to build only for arm64 architecture.

**Blocked:** Awaiting A1.5 (Alpha build.zig hard-lock) confirmation.

### Files/Paths to Modify
- `macos/Ghostty.xcodeproj/project.pbxproj`

### Commands Allowed
```bash
# Before modification - check current settings
xcodebuild -project macos/Ghostty.xcodeproj -scheme Ghostty -showBuildSettings | grep ARCHS
```

### Compile Steps (Execute in Phase B Only)
```bash
# Verification build - arm64 only
xcodebuild -project macos/Ghostty.xcodeproj -scheme Ghostty -arch arm64 build
```

---

## G1.5 P0 Acceptance Execution ⭐ CRITICAL

| Property | Value |
|----------|-------|
| **ID** | G1.5 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 4 hours |
| **Prerequisites** | B1.11 (Beta Wave 1 Gate) |
| **Deliverable** | `docs/team-gamma/W1_G1.5_P0_Acceptance_Report.md` |

### Objective
Execute full P0 (basic functionality) acceptance testing to ensure app launches and basic I/O works.

**Blocked:** Awaiting B1.11 (Beta Wave 1 Gate) confirmation.

### P0 Test Cases
| ID | Test | Expected Result |
|----|------|-----------------|
| P0-01 | App Launch | No crash, window displays |
| P0-02 | Shell Init | Default shell starts |
| P0-03 | Command Exec | `ls`, `cd`, `echo` work |
| P0-04 | Chinese Input | Input method available |
| P0-05 | Chinese Display | Characters render correctly |
| P0-06 | Retina Render | Text is crisp, no blur |
| P0-07 | Scrolling | Mouse/trackpad scroll works |
| P0-08 | Copy/Paste | Cmd+C/V functional |
| P0-09 | Window Resize | Drag resize smooth |
| P0-10 | SSH Connect | `ssh localhost` works |

### Compile Steps (Execute in Phase B Only)
```bash
# Build ReleaseFast
zig build -Doptimize=ReleaseFast

# Launch app for manual testing
open zig-out/Ghostty.app
```

---

## G1.6 Chinese Input Verification

| Property | Value |
|----------|-------|
| **ID** | G1.6 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 1 hour |
| **Prerequisites** | G1.5 |
| **Deliverable** | `docs/team-gamma/W1_G1.6_Chinese_Input_Report.md` |

### Objective
Verify Chinese input methods work correctly in the terminal.

**Blocked:** Awaiting G1.5 (P0 acceptance build + results).

### Test Cases
- [ ] System Pinyin input
- [ ] System Wubi (if available)
- [ ] Sogou Input (if installed)
- [ ] Baidu Input (if installed)
- [ ] Input method switching
- [ ] Candidate word selection
- [ ] Mixed Chinese/English input
- [ ] Special symbol input

### Compile Steps
**No compilation - uses app built in G1.5.**

---

## G1.7 Basic Regression Testing

| Property | Value |
|----------|-------|
| **ID** | G1.7 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | G1.5 |
| **Deliverable** | `docs/team-gamma/W1_G1.7_Basic_Regression_Report.md` |

### Objective
Verify basic macOS app functionality has not regressed.

**Blocked:** Awaiting G1.5 (P0 acceptance build + results).

### Test Cases
- [ ] New Window (Cmd+N)
- [ ] Close Window (Cmd+W)
- [ ] Font Size Adjust (Cmd++/-)
- [ ] Fullscreen Toggle
- [ ] Config File Loading
- [ ] Preferences Window

### Compile Steps
**No compilation - uses app built in G1.5.**

---

# Wave 2 Tasks (Days 6-15)

## G2.1 Intel Special-Case Code Location

| Property | Value |
|----------|-------|
| **ID** | G2.1 |
| **Status** | `[ ] TODO` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | G1.1 |
| **Deliverable** | `docs/team-gamma/W2_G2.1_Intel_SpecialCase_Locations.md` |

### Objective
Create detailed inventory of all Intel-specific conditional code paths.

### Commands Allowed (Read-Only)
```bash
rg "#if arch|x86_64|intel" macos/Sources/ --type swift -C 3
rg "processInfo.*isTranslated" macos/Sources/ --type swift -C 3
```

### Compile Steps
**No compilation in this task.**

---

## G2.2 Intel Special-Case Removal

| Property | Value |
|----------|-------|
| **ID** | G2.2 |
| **Status** | `[ ] TODO` |
| **Estimated Time** | 4 hours |
| **Prerequisites** | G2.1 |
| **Deliverable** | Modified Swift files (based on G2.1 findings) |

### Objective
Remove all Intel-specific code paths from Swift frontend.

### Modification Principles
- Delete `#if arch(x86_64)` branches entirely
- Keep content of `#if arch(arm64)` but remove the conditional
- Remove Intel-specific optimizations

### Compile Steps
**No compilation in this task (compile at G2.5).**

---

## G2.3 Rosetta 2 Detection Implementation

| Property | Value |
|----------|-------|
| **ID** | G2.3 |
| **Status** | `[ ] TODO` |
| **Estimated Time** | 3 hours |
| **Prerequisites** | None |
| **Deliverable** | New Swift file in `macos/Sources/Helpers/` |

### Objective
Implement runtime detection of Rosetta 2 translation environment.

### Files to Create/Modify
- `macos/Sources/Helpers/EnvironmentDiagnostics.swift` (new file)

### Compile Steps
**No compilation in this task (compile at G2.5).**

---

## G2.4 macOS Version Check Implementation

| Property | Value |
|----------|-------|
| **ID** | G2.4 |
| **Status** | `[ ] TODO` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | None |
| **Deliverable** | Code in `macos/Sources/Helpers/EnvironmentDiagnostics.swift` |

### Objective
Implement macOS version checking to require macOS 14 Sonoma or higher.

### Compile Steps
**No compilation in this task (compile at G2.5).**

---

## G2.5 Runtime Diagnostics Integration

| Property | Value |
|----------|-------|
| **ID** | G2.5 |
| **Status** | `[ ] TODO` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | G2.3, G2.4 |
| **Deliverable** | Integration in app entry point |

### Objective
Integrate environment diagnostics into app startup flow.

### Files to Modify
- `macos/Sources/App/macOS/AppDelegate.swift` or app entry point

### Compile Steps (Execute in Phase B Only)
```bash
# Build to verify diagnostics integration
zig build -Doptimize=ReleaseFast
```

---

## G2.6 Split/Tab Feature Regression Testing

| Property | Value |
|----------|-------|
| **ID** | G2.6 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | B2.11 (Beta Wave 2 Gate) |
| **Deliverable** | Test report in G2.9 document |

### Objective
Test split and tab functionality works correctly.

**Blocked:** Awaiting B2.11 (Beta Wave 2 Gate) confirmation.

### Test Cases
| Function | Shortcut | Expected |
|----------|----------|----------|
| Horizontal Split | Cmd+D | Window splits horizontally |
| Vertical Split | Cmd+Shift+D | Window splits vertically |
| New Tab | Cmd+T | New tab opens |
| Close Tab | Cmd+W | Current tab closes |
| Switch Tab | Cmd+1-9 | Switch to tab N |
| Navigate Splits | Cmd+[ / ] | Focus moves between splits |

### Compile Steps
**No compilation - uses app built in G2.5.**

---

## G2.7 External Display Testing

| Property | Value |
|----------|-------|
| **ID** | G2.7 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 1 hour |
| **Prerequisites** | B2.11 |
| **Deliverable** | Test report in G2.9 document |

### Objective
Verify rendering on external displays with various DPI settings.

**Blocked:** Awaiting B2.11 (Beta Wave 2 Gate) confirmation.

### Test Cases
- [ ] Built-in Retina display
- [ ] External 4K display
- [ ] External non-Retina display
- [ ] Window dragged between displays
- [ ] DPI switching behavior

### Compile Steps
**No compilation - uses app built in G2.5.**

---

## G2.8 8-Hour Stability Test

| Property | Value |
|----------|-------|
| **ID** | G2.8 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 8 hours (background) |
| **Prerequisites** | B2.11 |
| **Deliverable** | `docs/team-gamma/stability/W2_G2.8_8h_Stability_Log.md` |

### Objective
Run extended stability test to verify no memory leaks or crashes.

**Blocked:** Awaiting B2.11 (Beta Wave 2 Gate) confirmation.

### Success Criteria
- Memory usage < 500MB after 8 hours
- No crashes
- Responsive throughout

### Test Script
```bash
#!/bin/bash
LOG_FILE="stability_test_$(date +%Y%m%d_%H%M%S).log"
echo "Starting 8-hour stability test..." | tee -a $LOG_FILE
for i in {1..480}; do
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")
    MEM=$(ps -o rss= -p $(pgrep -x ghostty) 2>/dev/null | awk '{print $1/1024}')
    if [[ -z "$MEM" ]]; then
        echo "$TIMESTAMP: ❌ Process not found!" | tee -a $LOG_FILE
        exit 1
    fi
    echo "$TIMESTAMP: Memory: ${MEM}MB" | tee -a $LOG_FILE
    sleep 60
done
echo "Stability test completed!" | tee -a $LOG_FILE
```

### Compile Steps
**No compilation - uses app built in G2.5.**

---

## G2.9 P1 Full Acceptance

| Property | Value |
|----------|-------|
| **ID** | G2.9 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 3 hours |
| **Prerequisites** | G2.6, G2.7, G2.8 |
| **Deliverable** | `docs/team-gamma/W2_G2.9_P1_Acceptance_Report.md` |

### Objective
Execute full P1 acceptance testing suite.

**Blocked:** Awaiting G2.6/G2.7/G2.8 completion (B2.11 gate required).

### P1 Test Cases
| ID | Test | Expected | Status |
|----|------|----------|--------|
| P1-01 | All P0 tests | Still passing | |
| P1-02 | Split functionality | Normal | |
| P1-03 | Tab functionality | Normal | |
| P1-04 | External display | Renders correctly | |
| P1-05 | 8h stability | Memory < 500MB | |
| P1-06 | No cross-platform residue | Code check passes | |

### Compile Steps
**No compilation - uses app built in G2.5.**

---

## G2.10 UX Regression Testing

| Property | Value |
|----------|-------|
| **ID** | G2.10 |
| **Status** | `[!] BLOCKED` |
| **Estimated Time** | 2 hours |
| **Prerequisites** | G2.9 |
| **Deliverable** | `docs/team-gamma/W2_G2.10_UX_Regression_Report.md` |

### Objective
Verify user experience is consistent with upstream Ghostty.

**Blocked:** Awaiting G2.9 completion.

### Test Areas
- [ ] App launch time
- [ ] Window animations
- [ ] Menu responsiveness
- [ ] Keyboard shortcuts
- [ ] Mouse interactions
- [ ] Touch bar support (if applicable)
- [ ] Accessibility features

### Compile Steps
**No compilation - uses app built in G2.5.**

---

# Dependencies Summary

## Prerequisites from Team Alpha
| Prerequisite | Required By | Description |
|--------------|-------------|-------------|
| A1.5 | G1.4 | build.zig hard-lock to arm64 |
| A1.7 | G1.5 | verify.sh acceptance script |

## Prerequisites from Team Beta
| Prerequisite | Required By | Description |
|--------------|-------------|-------------|
| B1.11 | G1.5 | Wave 1 Gate verification |
| B2.11 | G2.6, G2.7, G2.8 | Wave 2 Gate verification |

---

# Deliverables Checklist

## Wave 1 Deliverables
- [ ] `docs/team-gamma/W1_G1.1_Xcode_Project_Analysis.md`
- [ ] `docs/team-gamma/W1_G1.2_Intel_Code_Inventory.md`
- [ ] `docs/C_API_SURFACE.md`
- [ ] `macos/Ghostty.xcodeproj/project.pbxproj` (modified)
- [ ] `docs/team-gamma/W1_G1.5_P0_Acceptance_Report.md`
- [ ] `docs/team-gamma/W1_G1.6_Chinese_Input_Report.md`
- [ ] `docs/team-gamma/W1_G1.7_Basic_Regression_Report.md`

## Wave 2 Deliverables
- [ ] `docs/team-gamma/W2_G2.1_Intel_SpecialCase_Locations.md`
- [ ] Swift files modified (Intel code removal)
- [ ] `macos/Sources/Helpers/EnvironmentDiagnostics.swift`
- [ ] `docs/team-gamma/stability/W2_G2.8_8h_Stability_Log.md`
- [ ] `docs/team-gamma/W2_G2.9_P1_Acceptance_Report.md`
- [ ] `docs/team-gamma/W2_G2.10_UX_Regression_Report.md`

---

*Phase A Complete - Task List Created*
*Date: 2026-01-11*
