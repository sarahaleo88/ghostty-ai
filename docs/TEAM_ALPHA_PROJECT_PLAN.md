# Team Alpha Wave 1 Project Plan
## ghostty-m2 Infrastructure & Build System

**Created:** 2026-01-11  
**Based on:** TEAM_ALPHA_TASKS.md v1.0.0  
**Timeline:** Days 1-5 (5 working days)  
**Total Estimated Hours:** ~21.5 hours

---

## Executive Summary

Team Alpha is responsible for establishing the foundational infrastructure for ghostty-m2, a macOS arm64-only version of Ghostty. Wave 1 focuses on:
- Repository setup and baseline verification
- Toolchain locking (Zig 0.13.0, Xcode 15+)
- Build system hardening (`build.zig` target lock)
- Verification scripts and CI/CD pipeline
- Cross-team integration coordination

**Critical Milestone:** Task A1.5 (build.zig target lock) is the key handoff point for Team Beta.

---

## Task Breakdown

### Day 1 Tasks (A1.1 - A1.4)
**Target Completion:** End of Day 1  
**Focus:** Repository setup and documentation baseline

#### A1.1 - Fork Creation & Baseline Verification
| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.1 |
| **Duration** | 2 hours |
| **Prerequisites** | None |
| **Deliverables** | Fork repository |
| **Acceptance Criteria** | Upstream code complete and compilable |
| **Priority** | P0 |

**Execution Steps:**
```bash
# 1. Fork upstream repository
gh repo fork ghostty-org/ghostty ghostty-m2 --clone

# 2. Verify upstream baseline
cd ghostty-m2
zig build -Doptimize=ReleaseFast

# 3. Record baseline commit
git log -1 --format="%H %s" > UPSTREAM_BASE.md
```

**Verification Commands:**
- `zig build -Doptimize=ReleaseFast` - Must succeed
- `zig build test` - Must succeed
- Application should launch

**Status:** [x] Complete


#### A1.2 - Create .zig-version
| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.2 |
| **Duration** | 0.5 hours |
| **Prerequisites** | A1.1 |
| **Deliverables** | `.zig-version` file |
| **Acceptance Criteria** | CI can read version number |
| **Priority** | P0 |

**File Content:**
```
0.13.0
```

**Verification:**
- File exists at repository root
- Content matches locked version

**Status:** [ ] Not Started

---

#### A1.3 - Create UPSTREAM_BASE.md
| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.3 |
| **Duration** | 1 hour |
| **Prerequisites** | A1.1 |
| **Deliverables** | `UPSTREAM_BASE.md` |
| **Acceptance Criteria** | Format correct, information complete |
| **Priority** | P1 |

**File Template:**
```markdown
# Upstream Base

| Attribute | Value |
|-----------|-------|
| Upstream Repository | ghostty-org/ghostty |
| Baseline Commit | <commit-hash> |
| Baseline Date | <date> |
| Baseline Tag | <tag-if-any> |

## Baseline Verification

- [x] `zig build` successful
- [x] `zig build test` successful  
- [x] Application launches
```

**Status:** [ ] Not Started

---

#### A1.4 - Create TOOLCHAIN.lock.md
| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.4 |
| **Duration** | 1 hour |
| **Prerequisites** | A1.1 |
| **Deliverables** | `TOOLCHAIN.lock.md` |
| **Acceptance Criteria** | Version numbers explicit |
| **Priority** | P0 |

**File Template:**
```markdown
# Toolchain Lock

| Tool | Version | Source |
|------|---------|--------|
| Zig | 0.13.0 | ziglang.org |
| Xcode | 15.0+ | App Store |
| macOS SDK | 14.0+ | Xcode |
| LLVM | (Zig bundled) | - |

## Verification Commands

\`\`\`bash
zig version    # Should output 0.13.0
xcodebuild -version
xcrun --show-sdk-version
\`\`\`
```

**Status:** [ ] Not Started

---

### Day 2 Tasks (A1.5 - A1.6)
**Target Completion:** End of Day 2
**Focus:** Build system hardening (CRITICAL HANDOFF POINT)

#### A1.5 - build.zig Target Lock ⭐ CRITICAL TASK
| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.5 |
| **Duration** | 3 hours |
| **Prerequisites** | A1.2 |
| **Deliverables** | Modified `build.zig` |
| **Acceptance Criteria** | Non arm64-macos build fails with error |
| **Priority** | P0 (CRITICAL) |
| **Integration Point** | **Notify Team Beta upon completion** |

**Implementation Code:**
```zig
// Add at beginning of build.zig - target validation
const required_target = std.Target.Query{
    .cpu_arch = .aarch64,
    .os_tag = .macos,
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});

    // Hard lock check
    if (target.result.cpu.arch != .aarch64 or target.result.os.tag != .macos) {
        @panic("ghostty-m2 only supports aarch64-macos (Apple Silicon)");
    }

    // ... existing build logic
}
```

**Verification Commands:**
```bash
# Normal build should succeed
zig build -Doptimize=ReleaseFast

# Attempting other targets should fail
zig build -Dtarget=x86_64-linux  # Should panic
```

**⚠️ POST-COMPLETION ACTION REQUIRED:**
Send notification to Team Beta using template:
```
@Team-Beta

build.zig hard lock complete ✅

Changes:
- Target locked to aarch64-macos
- Non arm64 compilation will panic

Verification:
zig build -Doptimize=ReleaseFast  # Should succeed
zig build -Dtarget=x86_64-linux   # Should fail

You can now begin GTK removal work.

Commit: <hash>
```

**Status:** [ ] Not Started

---

#### A1.6 - Create verify_toolchain.sh
| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.6 |
| **Duration** | 2 hours |
| **Prerequisites** | A1.4 |
| **Deliverables** | `scripts/verify_toolchain.sh` |
| **Acceptance Criteria** | Script executable, checks complete |
| **Priority** | P0 |

**Verification:**
```bash
chmod +x scripts/verify_toolchain.sh
./scripts/verify_toolchain.sh
```

**Status:** [ ] Not Started

---

### Day 3 Tasks (A1.7 - A1.8)
**Target Completion:** End of Day 3
**Focus:** Core verification and testing scripts

#### A1.7 - Create verify.sh ⭐ CORE ACCEPTANCE SCRIPT

| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.7 |
| **Duration** | 3 hours |
| **Prerequisites** | A1.6 |
| **Deliverables** | `scripts/verify.sh` |
| **Acceptance Criteria** | Full workflow executable |
| **Priority** | P0 |

**Status:** [x] Complete


#### A1.8 - Create stress_output.sh

| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.8 |
| **Duration** | 1 hour |
| **Prerequisites** | None |
| **Deliverables** | `scripts/stress_output.sh` |
| **Acceptance Criteria** | Stress test functional |
| **Priority** | P1 |

**Status:** [x] Complete


### Day 4 Tasks (A1.9 - A1.11)
**Target Completion:** End of Day 4
**Focus:** CI/CD pipeline and documentation

#### A1.9 - CI Pipeline Deployment

| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.9 |
| **Duration** | 4 hours |
| **Prerequisites** | A1.7 |
| **Deliverables** | `.github/workflows/ci.yml` |
| **Acceptance Criteria** | PR auto-triggers build |
| **Priority** | P1 |

**Status:** [x] Complete


#### A1.10 - Initialize Quarantine Registry

| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.10 |
| **Duration** | 1 hour |
| **Prerequisites** | None |
| **Deliverables** | `docs/QUARANTINE_REGISTRY.md` |
| **Acceptance Criteria** | Format correct |
| **Priority** | P1 |

**Status:** [x] Complete


#### A1.11 - Create REMOVED_FEATURES.md

| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.11 |
| **Duration** | 1 hour |
| **Prerequisites** | None |
| **Deliverables** | `REMOVED_FEATURES.md` |
| **Acceptance Criteria** | Template ready |
| **Priority** | P1 |

**Status:** [x] Complete


### Day 5 Tasks (A1.12)
**Target Completion:** End of Day 5
**Focus:** Integration and coordination

#### A1.12 - Wave 1 Integration Coordination

| Attribute | Value |
|-----------|-------|
| **Task ID** | A1.12 |
| **Duration** | 2 hours |
| **Prerequisites** | All Wave 1 tasks |
| **Deliverables** | Integration complete, Tag created |
| **Acceptance Criteria** | wave1-done Tag created |
| **Priority** | P0 |

**Integration Flow:**
```bash
# 1. Confirm all team PRs ready
# 2. Merge in order
git checkout main
git merge wave1/alpha --no-ff -m "Merge Wave 1 Alpha"
./scripts/verify.sh

git merge wave1/beta --no-ff -m "Merge Wave 1 Beta"
./scripts/verify.sh

git merge wave1/gamma --no-ff -m "Merge Wave 1 Gamma"
./scripts/verify.sh

# 3. Create Tag
git tag -a wave1-done -m "Wave 1 complete - P0 passed"
git push origin wave1-done
```

**Status:** [ ] Not Started

---

## Timeline Overview (Gantt Chart Style)

```
┌─────────────────────────────────────────────────────────────────────────────┐
│ Day 1 │ A1.1 ████████  A1.2 ██  A1.3 ████  A1.4 ████                       │
│       │ (2h)           (0.5h)    (1h)       (1h)         Total: 4.5h       │
├───────┼─────────────────────────────────────────────────────────────────────┤
│ Day 2 │ A1.5 ⭐████████████████  A1.6 ████████                              │
│       │ (3h) CRITICAL           (2h)                     Total: 5h         │
│       │           ↓                                                         │
│       │     NOTIFY TEAM BETA                                               │
├───────┼─────────────────────────────────────────────────────────────────────┤
│ Day 3 │ A1.7 ⭐████████████████  A1.8 ████                                  │
│       │ (3h) CORE SCRIPT        (1h)                     Total: 4h         │
├───────┼─────────────────────────────────────────────────────────────────────┤
│ Day 4 │ A1.9 ████████████████████  A1.10 ████  A1.11 ████                  │
│       │ (4h) CI/CD                (1h)        (1h)        Total: 6h        │
├───────┼─────────────────────────────────────────────────────────────────────┤
│ Day 5 │ A1.12 ████████                                                      │
│       │ (2h) INTEGRATION                                  Total: 2h        │
│       │           ↓                                                         │
│       │     TAG: wave1-done                                                │
└─────────────────────────────────────────────────────────────────────────────┘
                                                   GRAND TOTAL: ~21.5 hours
```

---

## Dependency Graph

```
A1.1 (Fork Creation)
  │
  ├──→ A1.2 (.zig-version) ──→ A1.5 ⭐(build.zig lock) ──→ [NOTIFY BETA]
  │
  ├──→ A1.3 (UPSTREAM_BASE.md)
  │
  └──→ A1.4 (TOOLCHAIN.lock.md) ──→ A1.6 (verify_toolchain.sh)
                                          │
                                          └──→ A1.7 ⭐(verify.sh)
                                                    │
                                                    └──→ A1.9 (CI Pipeline)
                                                              │
A1.8 (stress_output.sh) ─────────────────────────────────────┤
A1.10 (Registry) ────────────────────────────────────────────┤
A1.11 (REMOVED_FEATURES.md) ─────────────────────────────────┤
                                                              │
                                                              └──→ A1.12 (Integration)
                                                                         │
                                                                         └──→ wave1-done TAG
```

---

## Integration Points with Other Teams

### Critical Handoff: A1.5 → Team Beta

| Aspect | Details |
|--------|---------|
| **Trigger** | A1.5 completion |
| **Recipient** | Team Beta |
| **Purpose** | Enable GTK removal work |
| **Method** | Slack/Issue notification |
| **Verification** | Beta confirms build.zig changes work |

**Notification Template:**
```
@Team-Beta

build.zig hard lock complete ✅

Changes:
- Target locked to aarch64-macos
- Non arm64 compilation will panic

Verification:
zig build -Doptimize=ReleaseFast  # Should succeed
zig build -Dtarget=x86_64-linux   # Should fail

You can now begin GTK removal work.

Commit: <hash>
```

### Alpha → Beta Interface

| Interface Point | Convention | Change Protocol |
|-----------------|------------|-----------------|
| Target Config | `required_target = aarch64-macos` | Alpha notifies Beta |
| Dependencies | `pkg/` directory structure maintained | Beta requests via PR |
| Build Steps | Step names unchanged | Requires dual review |
| Test Entry | `zig build test` interface stable | Immutable |

### Alpha → Gamma Interface

| Interface Point | Convention | Change Protocol |
|-----------------|------------|-----------------|
| Acceptance Scripts | Script names and exit codes | Alpha exclusive |
| CI Pipeline | Build artifact paths | Alpha exclusive |
| Xcode Build | Gamma provides commands, Alpha integrates | Collaborative |

---

## Risk Mitigation

### Risk Registry

| ID | Risk | Impact | Probability | Mitigation |
|----|------|--------|-------------|------------|
| R-A1 | CI Runner unavailable | High | Low | Backup self-hosted runner |
| R-A2 | Zig version compatibility issues | Medium | Medium | Strict version lock |
| R-A3 | build.zig change conflicts | Medium | Medium | Alpha exclusive maintenance |

### Rollback Strategies

**Single PR Rollback:**
```bash
git revert <commit>
```

**Full Wave Rollback:**
```bash
git reset --hard wave1-start
git push --force-with-lease
```

### Contingency Plans

1. **CI Runner Issue:**
   - Primary: Use GitHub-hosted `macos-14` runner
   - Fallback: Self-hosted Apple Silicon machine
   - Emergency: Local build verification only

2. **Zig Version Problems:**
   - Lock to exact version in `.zig-version`
   - Pin in CI with `goto-bus-stop/setup-zig@v2`
   - Document known working commit

3. **Build Conflicts:**
   - Alpha has exclusive `build.zig` ownership
   - All changes via Alpha PR review
   - Revert problematic commits immediately

---

## Quick Reference Commands

```bash
# Full acceptance workflow
./scripts/verify.sh

# Toolchain verification only
./scripts/verify_toolchain.sh

# Build release version
zig build -Doptimize=ReleaseFast

# Run tests
zig build test

# Create Wave Tag
git tag -a wave1-done -m "Wave 1 complete"

# Check Zig version
zig version

# Check architecture
uname -m
```

---

## Wave 1 Completion Checklist

### Pre-Integration Verification

- [x] A1.1: Fork creation successful
- [x] A1.2: `.zig-version` file exists with `0.15.2`
- [x] A1.3: `UPSTREAM_BASE.md` content complete
- [x] A1.4: `TOOLCHAIN.lock.md` versions explicit
- [x] A1.5: build.zig hard lock effective
- [x] A1.6: `verify_toolchain.sh` executable and passing
- [x] A1.7: `verify.sh` full workflow created
- [x] A1.8: `stress_output.sh` created
- [x] A1.9: CI pipeline created
- [x] A1.10: Registry initialized
- [x] A1.11: `REMOVED_FEATURES.md` template ready

### Integration Sign-off

- [ ] All Alpha tasks complete
- [ ] Team Beta notified of A1.5 completion
- [ ] Team Gamma notified of CI readiness
- [ ] `./scripts/verify.sh` passes on main branch
- [ ] `wave1-done` tag created and pushed
- [ ] All teams confirmed ready for Wave 2

---

## Ownership & Exclusive Files

**Alpha Exclusive (🔒):**
- `build.zig`
- `build.zig.zon`
- `.zig-version`
- `scripts/*`
- `.github/workflows/*`
- `UPSTREAM_BASE.md`
- `TOOLCHAIN.lock.md`

**Collaborative (🔵):**
- `docs/QUARANTINE_REGISTRY.md` - Alpha maintains, Beta/Gamma contribute
- `docs/adr/*` - All teams contribute
- `REMOVED_FEATURES.md` - Alpha creates, Beta/Gamma update

---

*Team Alpha - Building the Foundation for Parallel Development*
