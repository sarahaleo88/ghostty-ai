# Team Alpha 任务文档
## Infrastructure & Build System

**文档版本:** 1.0.0  
**最后更新:** 2026-01-11  
**基于规格:** GHOSTTY_M2_SPEC v1.0.1

---

## 1. 团队概述

### 1.1 团队使命

Team Alpha 负责构建基础设施、工具链锁定、CI/CD 流水线和验收脚本。作为项目的基石团队，Alpha 的交付物是其他团队工作的前提条件。

### 1.2 核心职责

| 职责领域 | 具体内容 | 优先级 |
|----------|----------|--------|
| **构建系统** | build.zig 维护、target 硬锁定 | P0 |
| **工具链管理** | Zig 版本锁定、SDK 版本锁定 | P0 |
| **CI/CD** | GitHub Actions 流水线 | P1 |
| **验收脚本** | verify.sh 系列脚本 | P0 |
| **文档管理** | Registry、ADR、基线文档 | P1 |
| **集成协调** | Wave 集成点管理 | P0 |

### 1.3 技能要求

| 技能 | 级别 | 用途 |
|------|------|------|
| Zig 构建系统 | 精通 | build.zig 配置和优化 |
| Shell 脚本 | 精通 | 验收脚本编写 |
| GitHub Actions | 熟练 | CI/CD 流水线 |
| Git 工作流 | 熟练 | 分支管理、集成协调 |
| macOS 开发环境 | 熟练 | Xcode SDK、签名配置 |

### 1.4 负责目录

```
ghostty-m2/
├── build.zig              # 🔒 Alpha 独占维护
├── build.zig.zon          # 🔒 Alpha 独占维护
├── .zig-version           # 🔒 Alpha 创建和维护
├── scripts/               # 🔒 Alpha 独占维护
│   ├── verify.sh
│   ├── verify_toolchain.sh
│   ├── verify_fonts.sh
│   └── stress_output.sh
├── .github/
│   └── workflows/         # 🔒 Alpha 独占维护
├── docs/
│   ├── QUARANTINE_REGISTRY.md    # 🔵 Alpha 维护，Beta/Gamma 贡献
│   ├── adr/                       # 🔵 所有团队贡献
│   └── *.md
├── UPSTREAM_BASE.md       # 🔒 Alpha 创建
├── TOOLCHAIN.lock.md      # 🔒 Alpha 创建
└── REMOVED_FEATURES.md    # 🔵 Alpha 创建，Beta/Gamma 更新
```

---

## 2. 项目背景（共享上下文）

### 2.1 项目目标

将 Ghostty 从跨平台终端模拟器瘦身为 **macOS arm64 专用版本**，目标代号 `ghostty-m2`。

### 2.2 关键约束

| 约束 | 规格 | 验证方式 |
|------|------|----------|
| 目标平台 | macOS 14+ (Sonoma), arm64 only | build.zig 硬锁 |
| Zig 版本 | 0.13.0 (或上游锁定版本) | .zig-version |
| Xcode 版本 | 15.0+ | verify_toolchain.sh |
| GPU 后端 | Metal only | 编译检查 |
| 字体后端 | CoreText only (HarfBuzz 保留) | 编译检查 |

### 2.3 Never-Touch 区域

**以下目录/文件任何团队都不得修改：**

```
src/terminal/     # VT 状态机
src/termio/       # PTY/IO
src/unicode/      # Unicode 处理
src/input/        # 输入处理核心
src/simd/         # SIMD 优化（仅允许 Quarantine）
```

---

## 3. Wave 1 任务清单 (Days 1-5)

### 3.1 任务总览

**目标:** 建立基础设施，使项目能够在 arm64 macOS 上编译运行

**总估时:** ~21.5 小时（约 3 个工作日）

### 3.2 详细任务

#### A1.1 Fork 创建与基线验证

| 属性 | 值 |
|------|-----|
| **ID** | A1.1 |
| **估时** | 2 小时 |
| **前置** | 无 |
| **交付物** | Fork 仓库 |
| **验收标准** | 上游代码完整，可编译 |

**执行步骤：**
```bash
# 1. Fork 上游仓库
gh repo fork ghostty-org/ghostty ghostty-m2 --clone

# 2. 验证上游基线
cd ghostty-m2
zig build -Doptimize=ReleaseFast

# 3. 记录基线 commit
git log -1 --format="%H %s" > UPSTREAM_BASE.md
```

---

#### A1.2 创建 .zig-version

| 属性 | 值 |
|------|-----|
| **ID** | A1.2 |
| **估时** | 0.5 小时 |
| **前置** | A1.1 |
| **交付物** | `.zig-version` 文件 |
| **验收标准** | CI 可读取版本号 |

**文件内容：**
```
0.13.0
```

---

#### A1.3 创建 UPSTREAM_BASE.md

| 属性 | 值 |
|------|-----|
| **ID** | A1.3 |
| **估时** | 1 小时 |
| **前置** | A1.1 |
| **交付物** | `UPSTREAM_BASE.md` |
| **验收标准** | 格式正确，信息完整 |

**文件模板：**
```markdown
# Upstream Base

| 属性 | 值 |
|------|-----|
| 上游仓库 | ghostty-org/ghostty |
| 基线 Commit | <commit-hash> |
| 基线日期 | <date> |
| 基线 Tag | <tag-if-any> |

## 基线验证

- [x] `zig build` 成功
- [x] `zig build test` 成功
- [x] 应用可启动
```

---

#### A1.4 创建 TOOLCHAIN.lock.md

| 属性 | 值 |
|------|-----|
| **ID** | A1.4 |
| **估时** | 1 小时 |
| **前置** | A1.1 |
| **交付物** | `TOOLCHAIN.lock.md` |
| **验收标准** | 版本号明确 |

**文件模板：**
```markdown
# Toolchain Lock

| 工具 | 版本 | 来源 |
|------|------|------|
| Zig | 0.13.0 | ziglang.org |
| Xcode | 15.0+ | App Store |
| macOS SDK | 14.0+ | Xcode |
| LLVM | (Zig bundled) | - |

## 验证命令

\`\`\`bash
zig version    # 应输出 0.13.0
xcodebuild -version
xcrun --show-sdk-version
\`\`\`
```

---

#### A1.5 build.zig 硬锁 Target ⭐ 关键任务

| 属性 | 值 |
|------|-----|
| **ID** | A1.5 |
| **估时** | 3 小时 |
| **前置** | A1.2 |
| **交付物** | 修改后的 `build.zig` |
| **验收标准** | 非 arm64-macos 编译报错 |

**修改要点：**
```zig
// 在 build.zig 开头添加 target 验证
const required_target = std.Target.Query{
    .cpu_arch = .aarch64,
    .os_tag = .macos,
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});

    // 硬锁定检查
    if (target.result.cpu.arch != .aarch64 or target.result.os.tag != .macos) {
        @panic("ghostty-m2 only supports aarch64-macos (Apple Silicon)");
    }

    // ... 原有构建逻辑
}
```

**验证命令：**
```bash
# 正常编译应成功
zig build -Doptimize=ReleaseFast

# 尝试其他 target 应失败
zig build -Dtarget=x86_64-linux  # 应 panic
```

**⚠️ 此任务完成后通知 Team Beta**

---

#### A1.6 创建 verify_toolchain.sh

| 属性 | 值 |
|------|-----|
| **ID** | A1.6 |
| **估时** | 2 小时 |
| **前置** | A1.4 |
| **交付物** | `scripts/verify_toolchain.sh` |
| **验收标准** | 脚本可执行，检查完整 |

**脚本框架：**
```bash
#!/bin/bash
set -euo pipefail

echo "=== Toolchain Verification ==="

# 检查 Zig 版本
EXPECTED_ZIG="0.13.0"
ACTUAL_ZIG=$(zig version)
if [[ "$ACTUAL_ZIG" != "$EXPECTED_ZIG" ]]; then
    echo "❌ Zig version mismatch: expected $EXPECTED_ZIG, got $ACTUAL_ZIG"
    exit 1
fi
echo "✅ Zig version: $ACTUAL_ZIG"

# 检查架构
ARCH=$(uname -m)
if [[ "$ARCH" != "arm64" ]]; then
    echo "❌ Architecture mismatch: expected arm64, got $ARCH"
    exit 1
fi
echo "✅ Architecture: $ARCH"

# 检查 macOS 版本
MACOS_VERSION=$(sw_vers -productVersion)
MAJOR_VERSION=$(echo $MACOS_VERSION | cut -d. -f1)
if [[ "$MAJOR_VERSION" -lt 14 ]]; then
    echo "❌ macOS version too old: $MACOS_VERSION (need 14+)"
    exit 1
fi
echo "✅ macOS version: $MACOS_VERSION"

# 检查 Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "❌ Xcode not found"
    exit 1
fi
XCODE_VERSION=$(xcodebuild -version | head -1)
echo "✅ $XCODE_VERSION"

echo ""
echo "=== All checks passed ==="
```

---

#### A1.7 创建 verify.sh ⭐ 核心验收脚本

| 属性 | 值 |
|------|-----|
| **ID** | A1.7 |
| **估时** | 3 小时 |
| **前置** | A1.6 |
| **交付物** | `scripts/verify.sh` |
| **验收标准** | 全流程可执行 |

**脚本框架：**
```bash
#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo "=== Ghostty M2 Verification ==="
echo "Project root: $PROJECT_ROOT"
echo ""

# Step 1: 工具链验证
echo "[1/5] Verifying toolchain..."
"$SCRIPT_DIR/verify_toolchain.sh"

# Step 2: 编译检查
echo "[2/5] Building..."
cd "$PROJECT_ROOT"
zig build -Doptimize=ReleaseFast

# Step 3: 测试
echo "[3/5] Running tests..."
zig build test

# Step 4: 应用启动检查
echo "[4/5] Checking application..."
APP_PATH="zig-out/bin/ghostty"
if [[ ! -f "$APP_PATH" ]]; then
    echo "❌ Application binary not found"
    exit 1
fi
echo "✅ Application binary exists"

# Step 5: 架构验证
echo "[5/5] Verifying architecture..."
ARCH=$(file "$APP_PATH" | grep -o 'arm64')
if [[ -z "$ARCH" ]]; then
    echo "❌ Binary is not arm64"
    exit 1
fi
echo "✅ Binary is arm64"

echo ""
echo "=== All verifications passed ==="
```

---

#### A1.8 创建 stress_output.sh

| 属性 | 值 |
|------|-----|
| **ID** | A1.8 |
| **估时** | 1 小时 |
| **前置** | 无 |
| **交付物** | `scripts/stress_output.sh` |
| **验收标准** | 压测有效 |

**脚本框架：**
```bash
#!/bin/bash
# 高速输出压测脚本

echo "=== Output Stress Test ==="

# 测试1: 连续输出
echo "[Test 1] Continuous output..."
for i in {1..10000}; do
    echo "Line $i: $(date)"
done

# 测试2: 大块数据
echo "[Test 2] Large chunk output..."
yes "STRESS TEST LINE" | head -n 50000

# 测试3: 彩色输出
echo "[Test 3] Color output..."
for i in {0..255}; do
    printf "\e[38;5;${i}m█"
done
printf "\e[0m\n"

echo "=== Stress test complete ==="
```

---

#### A1.9 CI 流水线部署

| 属性 | 值 |
|------|-----|
| **ID** | A1.9 |
| **估时** | 4 小时 |
| **前置** | A1.7 |
| **交付物** | `.github/workflows/ci.yml` |
| **验收标准** | PR 自动触发构建 |

**CI 配置框架：**
```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: macos-14  # Apple Silicon runner
    steps:
      - uses: actions/checkout@v4

      - name: Setup Zig
        uses: goto-bus-stop/setup-zig@v2
        with:
          version: 0.13.0

      - name: Verify Toolchain
        run: ./scripts/verify_toolchain.sh

      - name: Build
        run: zig build -Doptimize=ReleaseFast

      - name: Test
        run: zig build test

      - name: Full Verification
        run: ./scripts/verify.sh
```

---

#### A1.10 初始化 Quarantine Registry

| 属性 | 值 |
|------|-----|
| **ID** | A1.10 |
| **估时** | 1 小时 |
| **前置** | 无 |
| **交付物** | `docs/QUARANTINE_REGISTRY.md` |
| **验收标准** | 格式正确 |

**文件模板：**
```markdown
# Quarantine Registry

## 活跃隔离项

| ID | 模块 | 原因 | 登记日期 | 复查日期 | 状态 |
|----|------|------|----------|----------|------|
| Q001 | - | - | - | - | 空 |

## 状态说明

- **ACTIVE**: 隔离中，定期复查
- **RESOLVED**: 已处理（删除或保留）
- **EXPIRED**: 超期未处理，需升级

## 复查流程

1. 每周五检查 ACTIVE 条目
2. 超过复查日期的标记为 EXPIRED
3. EXPIRED 条目需在下一 Wave 处理
```

---

#### A1.11 创建 REMOVED_FEATURES.md

| 属性 | 值 |
|------|-----|
| **ID** | A1.11 |
| **估时** | 1 小时 |
| **前置** | 无 |
| **交付物** | `REMOVED_FEATURES.md` |
| **验收标准** | 模板就绪 |

---

#### A1.12 Wave 1 集成协调

| 属性 | 值 |
|------|-----|
| **ID** | A1.12 |
| **估时** | 2 小时 |
| **前置** | 全部 Wave 1 任务 |
| **交付物** | 集成完成，打 Tag |
| **验收标准** | wave1-done Tag 创建 |

**集成流程：**
```bash
# 1. 确认所有团队 PR 就绪
# 2. 按顺序合并
git checkout main
git merge wave1/alpha --no-ff -m "Merge Wave 1 Alpha"
./scripts/verify.sh

git merge wave1/beta --no-ff -m "Merge Wave 1 Beta"
./scripts/verify.sh

git merge wave1/gamma --no-ff -m "Merge Wave 1 Gamma"
./scripts/verify.sh

# 3. 打 Tag
git tag -a wave1-done -m "Wave 1 complete - P0 passed"
git push origin wave1-done
```

---

### 3.3 Wave 1 时间线

```
Day 1: A1.1, A1.2, A1.3, A1.4
Day 2: A1.5 ⭐ (完成后通知 Beta), A1.6
Day 3: A1.7, A1.8
Day 4: A1.9, A1.10, A1.11
Day 5: A1.12 (集成协调)
```

---

## 4. Wave 2 任务清单 (Days 6-15)

### 4.1 任务总览

**目标:** 持续维护基础设施，支持 Beta/Gamma 工作

**总估时:** ~20 小时（约 4 个工作日）

### 4.2 详细任务

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| A2.1 | Registry 持续维护 | 4h | A1.10 | 更新记录 | 无过期条目 |
| A2.2 | CI 问题支持 | 4h | A1.9 | 问题解决 | CI 稳定绿色 |
| A2.3 | 创建 verify_fonts.sh | 2h | - | 脚本 | 字体验证 |
| A2.4 | 文档完善 | 4h | - | 文档更新 | 完整准确 |
| A2.5 | CI 性能优化 | 3h | A2.2 | 配置优化 | 构建加速 |
| A2.6 | Wave 2 集成协调 | 3h | 全部 | 集成完成 | wave2-done |

---

## 5. 与其他团队的接口

### 5.1 Alpha → Beta 接口

**接口文件:** `build.zig`

| 接口点 | 约定 | 变更协议 |
|--------|------|----------|
| Target 配置 | `required_target = aarch64-macos` | Alpha 修改需通知 Beta |
| 依赖包注册 | `pkg/` 目录结构保持 | Beta 通过 PR 请求变更 |
| 构建 Step | Step 名称约定不变 | 变更需双方 Review |
| 测试入口 | `zig build test` 接口稳定 | 不可变 |

**交接时机:** A1.5 完成后立即通知 Beta

### 5.2 Alpha → Gamma 接口

**接口文件:** `scripts/verify.sh`, `.github/workflows/ci.yml`

| 接口点 | 约定 | 变更协议 |
|--------|------|----------|
| 验收脚本 | 脚本名称和退出码约定 | Alpha 独占维护 |
| CI 流水线 | 构建产物路径约定 | Alpha 独占维护 |
| Xcode 构建 | Gamma 提供命令，Alpha 集成 | 协商 |

### 5.3 通知模板

**A1.5 完成通知（发给 Beta）：**
```
@Team-Beta

build.zig 硬锁定已完成 ✅

变更内容：
- Target 锁定为 aarch64-macos
- 非 arm64 编译将 panic

验证方式：
zig build -Doptimize=ReleaseFast  # 应成功
zig build -Dtarget=x86_64-linux   # 应失败

你们现在可以开始 GTK 删除工作了。

Commit: <hash>
```

---

## 6. 风险与应急预案

### 6.1 风险清单

| ID | 风险 | 影响 | 概率 | 缓解措施 |
|----|------|------|------|----------|
| R-A1 | CI Runner 不可用 | 高 | 低 | 备用 self-hosted runner |
| R-A2 | Zig 版本兼容问题 | 中 | 中 | 严格版本锁定 |
| R-A3 | build.zig 变更冲突 | 中 | 中 | Alpha 独占维护 |

### 6.2 回滚策略

```bash
# 单 PR 回滚
git revert <commit>

# Wave 回滚
git reset --hard wave1-start
git push --force-with-lease
```

---

## 7. 关键命令速查

```bash
# 验收全流程
./scripts/verify.sh

# 单独验证工具链
./scripts/verify_toolchain.sh

# 构建发布版
zig build -Doptimize=ReleaseFast

# 运行测试
zig build test

# 创建 Wave Tag
git tag -a wave1-done -m "Wave 1 complete"

# 查看 Zig 版本
zig version

# 查看架构
uname -m
```

---

## 8. 检查清单

### Wave 1 完成检查清单

- [ ] Fork 创建成功
- [ ] `.zig-version` 文件存在
- [ ] `UPSTREAM_BASE.md` 内容完整
- [ ] `TOOLCHAIN.lock.md` 版本明确
- [ ] build.zig 硬锁定生效
- [ ] `verify_toolchain.sh` 可执行
- [ ] `verify.sh` 全流程通过
- [ ] CI 流水线运行正常
- [ ] Registry 初始化完成
- [ ] wave1-done Tag 已创建
- [ ] Beta/Gamma 团队已通知

---

*Team Alpha - 为并行开发奠定基础*

