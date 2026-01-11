# Ghostty M2 并行开发架构与任务分解文档
# Parallel Development Architecture & Task Breakdown

**版本 / Version:** 1.1.0  
**日期 / Date:** 2026-01-10  
**基于 / Based on:** GHOSTTY_M2_SPEC v1.0.1  
**状态 / Status:** 草案 / Draft

---

## 目录 / Table of Contents

1. [执行摘要](#1-执行摘要)
2. [团队架构设计](#2-团队架构设计)
3. [模块依赖与接口定义](#3-模块依赖与接口定义)
4. [并行开发时间线](#4-并行开发时间线)
5. [集成点与里程碑](#5-集成点与里程碑)
6. [任务分解清单](#6-任务分解清单)
7. [协作流程与沟通机制](#7-协作流程与沟通机制)
8. [风险识别与缓解](#8-风险识别与缓解)
9. [附录](#9-附录)

---

## 1. 执行摘要

### 1.1 并行开发目标

将 ghostty-m2 重构工作分解为三个可并行执行的工作流，通过明确的接口边界和集成点，最大化开发效率同时最小化合并冲突。

### 1.2 团队配置概览

```
┌─────────────────────────────────────────────────────────────────┐
│                    ghostty-m2 并行开发架构                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────┐   ┌─────────────┐   ┌─────────────┐          │
│  │  Team Alpha │   │  Team Beta  │   │ Team Gamma  │          │
│  │  (Infra)    │   │  (Core Zig) │   │  (Frontend) │          │
│  └──────┬──────┘   └──────┬──────┘   └──────┬──────┘          │
│         │                 │                 │                  │
│         ▼                 ▼                 ▼                  │
│  ┌─────────────┐   ┌─────────────┐   ┌─────────────┐          │
│  │ build.zig   │   │ src/renderer│   │ macos/      │          │
│  │ scripts/    │   │ src/font/   │   │ Swift UI    │          │
│  │ CI/CD       │   │ src/apprt/  │   │ C API       │          │
│  │ docs/       │   │ pkg/        │   │ Integration │          │
│  └─────────────┘   └─────────────┘   └─────────────┘          │
│                                                                 │
│  ════════════════════════════════════════════════════════════  │
│                    Never Touch Zone (共享只读)                  │
│         src/terminal/  src/termio/  src/unicode/               │
│  ════════════════════════════════════════════════════════════  │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### 1.3 关键约束

| 约束 | 说明 |
|------|------|
| **CI Always Green** | 任何 PR 合并前必须通过 `./scripts/verify.sh` |
| **Never Touch Zone** | `src/terminal/`, `src/termio/`, `src/unicode/` 禁止语义修改 |
| **接口冻结** | C API (`include/ghostty.h`) 在 Wave 1/2 为冻结面 |
| **单一验收入口** | 所有验证通过 `./scripts/verify.sh` 统一执行 || **三团队并行交付** | 任务必须可按目录所有权拆分；三条流水线可独立提交 PR；按固定集成窗口合并（减少长分支漂移） |




### 1.4 新增需求：可交付给三个团队并行开发

**定义：** 本文档必须能被拆成三份“可独立执行的任务包”（Alpha/Beta/Gamma），三组团队在 *不互相等待* 的前提下推进，并通过少量冻结接口完成集成。

**成功判据（必须同时满足）：**
- **同日并行**：三队每天都能各自产出可合并的 PR（允许仅文档/脚本/分析型 PR）。
- **冲突可控**：核心冲突点仅允许出现在 `build.zig` 与 `include/ghostty.h`，且有明确的变更治理流程。
- **集成节拍固定**：至少每 24h 有一次“集成窗口”把已绿 PR 合并到主干，避免 Wave 长分支漂移。
- **可审计**：每个任务都能映射到 Issue/PR（带 Team/Wave 标签）与验收脚本输出。

---

## 2. 团队架构设计

### 2.1 Team Alpha: Infrastructure & Build（基础设施团队）

**职责边界：** 构建系统、CI/CD、文档、验证脚本、工具链管理

**核心技能要求：**
- Zig 构建系统 (`build.zig`)
- GitHub Actions / CI 配置
- Shell 脚本编写
- 技术文档撰写

**负责模块：**
```
├── build.zig              # 主构建配置
├── .zig-version           # Zig 版本锁定
├── .github/workflows/     # CI 配置
├── scripts/               # 验证脚本
│   ├── verify.sh
│   ├── verify_toolchain.sh
│   ├── stress_output.sh
│   └── verify_fonts.sh
├── docs/                  # 文档
│   ├── QUARANTINE_REGISTRY.md
│   ├── C_API_SURFACE.md
│   └── adr/
├── UPSTREAM_BASE.md
├── TOOLCHAIN.lock.md
├── REMOVED_FEATURES.md
└── PRUNING_CONTRACT.md
```

**交付物：**
| 交付物 | Wave | 验收标准 |
|--------|------|----------|
| build.zig 硬锁 aarch64-macos | W1 | 非目标平台编译报错 |
| 验证脚本套件完整 | W1 | `verify.sh` 可执行 |
| CI 流水线就绪 | W1 | PR 自动触发构建测试 |
| 文档框架建立 | W1 | 所有必需文档存在 |
| Quarantine Registry 维护 | W1-W3 | 条目完整、按时裁决 |

---

### 2.2 Team Beta: Core Zig Pruning（核心代码瘦身团队）

**职责边界：** Zig 核心代码瘦身、渲染层纯化、字体层纯化、依赖包清理

**核心技能要求：**
- Zig 语言精通
- 图形渲染理解（Metal/OpenGL）
- 字体处理理解（CoreText/FreeType/HarfBuzz）
- 跨平台代码分析能力

**负责模块：**
```
├── src/
│   ├── apprt/
│   │   ├── gtk/           # Hard Delete
│   │   ├── embedded/      # Hard Delete
│   │   └── [保留 macOS 相关]
│   ├── renderer/
│   │   ├── Metal.zig      # 保留
│   │   ├── OpenGL.zig     # Hard Delete
│   │   └── opengl/        # Hard Delete
│   ├── font/
│   │   ├── [CoreText 路径] # 保留
│   │   └── [FreeType 路径] # Quarantine → Delete
│   └── os/
│       └── [跨平台代码清理]
├── pkg/
│   ├── fontconfig/        # Hard Delete
│   ├── freetype/          # Quarantine
│   ├── gtk4-layer-shell/  # Hard Delete
│   └── [保留必需包]
├── nix/                   # Hard Delete
├── flatpak/               # Hard Delete
├── snap/                  # Hard Delete
└── po/                    # Hard Delete
```

**交付物：**
| 交付物 | Wave | 验收标准 |
|--------|------|----------|
| GTK/embedded 前端删除 | W1 | 无 GTK 引用残留 |
| Nix/Flatpak/Snap 删除 | W1 | 构建不依赖 |
| OpenGL 渲染器删除 | W2 | Metal only |
| FreeType 路径删除 | W2 | CoreText only |
| 跨平台条件编译清理 | W2 | 无 linux/windows 分支 |
| SIMD arm64 收敛 | W3 | 无 x86 代码路径 |

---

### 2.3 Team Gamma: Frontend & Integration（前端集成团队）

**职责边界：** Swift/macOS 前端瘦身、C API 管理、集成测试、用户体验验证

**核心技能要求：**
- Swift / SwiftUI 开发
- macOS App 开发经验
- C/Zig 互操作理解
- 用户体验测试

**负责模块：**
```
├── macos/
│   ├── Sources/           # Swift 源码
│   ├── Ghostty.xcodeproj  # Xcode 项目配置
│   └── [删除 Intel/iOS 特判]
├── include/
│   └── ghostty.h          # C API 定义
└── [集成测试]
```

**交付物：**
| 交付物 | Wave | 验收标准 |
|--------|------|----------|
| Xcode target arm64-only | W1 | 无 x86_64 构建 |
| C API 清单文档 | W1 | 分类完整 |
| Intel 特判删除 | W2 | 无 x86_64 代码路径 |
| 运行时诊断实现 | W2 | Rosetta 检测正常 |
| P0/P1 验收通过 | W1/W2 | 全部检查项绿色 |
| 用户体验回归测试 | W1-W3 | 中文输入/分屏/Tab 正常 |

---

## 3. 模块依赖与接口定义

### 3.1 模块依赖图

```
                         ┌──────────────────┐
                         │   Application    │
                         │  (Ghostty.app)   │
                         └────────┬─────────┘
                                  │
                    ┌─────────────┼─────────────┐
                    ▼             ▼             ▼
            ┌───────────┐ ┌───────────┐ ┌───────────┐
            │  macOS/   │ │  C API    │ │  Config   │
            │  Swift UI │ │ (ghostty.h)│ │  System  │
            │ [Gamma]   │ │ [Frozen]  │ │ [Beta]    │
            └─────┬─────┘ └─────┬─────┘ └─────┬─────┘
                  │             │             │
                  └─────────────┼─────────────┘
                                ▼
                    ┌───────────────────────┐
                    │      libghostty       │
                    │    (Zig Core Lib)     │
                    └───────────┬───────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        ▼                       ▼                       ▼
┌───────────────┐     ┌───────────────┐     ┌───────────────┐
│   Renderer    │     │     Font      │     │    AppRT      │
│   [Beta]      │     │    [Beta]     │     │   [Beta]      │
│               │     │               │     │               │
│ ┌───────────┐ │     │ ┌───────────┐ │     │ ┌───────────┐ │
│ │   Metal   │ │     │ │ CoreText  │ │     │ │  macOS    │ │
│ │   only    │ │     │ │   only    │ │     │ │  only     │ │
│ └───────────┘ │     │ └───────────┘ │     │ └───────────┘ │
│ ┌───────────┐ │     │ ┌───────────┐ │     │ ┌───────────┐ │
│ │  OpenGL   │ │     │ │ FreeType  │ │     │ │   GTK     │ │
│ │  DELETE   │ │     │ │ QUARANTINE│ │     │ │  DELETE   │ │
│ └───────────┘ │     │ └───────────┘ │     │ └───────────┘ │
└───────────────┘     └───────┬───────┘     └───────────────┘
                              │
                              ▼
                    ┌───────────────┐
                    │   HarfBuzz    │
                    │   [保留]      │
                    └───────────────┘
                              │
════════════════════════════════════════════════════════════
                    NEVER TOUCH ZONE
════════════════════════════════════════════════════════════
                              │
        ┌─────────────────────┼─────────────────────┐
        ▼                     ▼                     ▼
┌───────────────┐   ┌───────────────┐   ┌───────────────┐
│  Terminal     │   │    Termio     │   │   Unicode     │
│  (VT State)   │   │  (PTY/IO)     │   │  (Processing) │
│  [只读]       │   │  [只读]       │   │  [只读]       │
└───────────────┘   └───────────────┘   └───────────────┘
```

### 3.2 接口定义

#### 3.2.1 Team Alpha ↔ Team Beta 接口

**接口文件:** `build.zig`

| 接口点 | 提供方 | 消费方 | 约定 |
|--------|--------|--------|------|
| Target 配置 | Alpha | Beta | `required_target = aarch64-macos` |
| 依赖包注册 | Alpha | Beta | `pkg/` 目录结构保持 |
| 构建 Step | Alpha | Beta | Step 名称约定不变 |
| 测试入口 | Alpha | Beta | `zig build test` 接口稳定 |

**变更协议:**
- Alpha 修改 build.zig 结构前，须通知 Beta
- Beta 添加/删除 pkg 前，须更新 Alpha 的依赖清单

#### 3.2.2 Team Beta ↔ Team Gamma 接口

**接口文件:** `include/ghostty.h`

| 接口点 | 提供方 | 消费方 | 约定 |
|--------|--------|--------|------|
| C API 签名 | Beta | Gamma | Wave 1/2 期间冻结 |
| 回调函数 | Gamma | Beta | 签名不可变 |
| 枚举/常量 | Beta | Gamma | 新增允许，删除须协商 |

**变更协议:**
- C API 变更须经双方 Code Review
- 删除 API 须提前 1 个 tag 标记 Deprecated
- 变更记录在 `docs/C_API_SURFACE.md`

#### 3.2.3 Team Alpha ↔ Team Gamma 接口

**接口文件:** `scripts/verify.sh`, `.github/workflows/ci.yml`

| 接口点 | 提供方 | 消费方 | 约定 |
|--------|--------|--------|------|
| 验收脚本 | Alpha | Gamma | 脚本名称和退出码约定 |
| CI 流水线 | Alpha | Gamma | 构建产物路径约定 |
| Xcode 构建 | Gamma | Alpha | 构建命令约定 |

### 3.3 代码冲突最小化策略

#### 3.3.1 目录级隔离

| 目录 | 主要负责团队 | 其他团队权限 |
|------|--------------|--------------|
| `build.zig` | Alpha | Beta/Gamma 只读（变更需协商） |
| `scripts/` | Alpha | 只读 |
| `.github/` | Alpha | 只读 |
| `docs/` | Alpha | Beta/Gamma 可贡献 ADR |
| `src/renderer/` | Beta | 只读 |
| `src/font/` | Beta | 只读 |
| `src/apprt/` | Beta | Gamma 可参与 macOS 相关 |
| `pkg/` | Beta | 只读 |
| `macos/` | Gamma | 只读 |
| `include/` | Beta (提供) / Gamma (消费) | 双方协商 |

#### 3.3.2 分支策略

```
main (保护分支)
  │
  ├── wave1/alpha     # Team Alpha Wave 1 工作分支
  ├── wave1/beta      # Team Beta Wave 1 工作分支
  ├── wave1/gamma     # Team Gamma Wave 1 工作分支
  │
  ├── wave2/alpha
  ├── wave2/beta
  └── wave2/gamma

合并顺序约定（每个 Wave）：
1. Alpha 先合并（基础设施就绪）
2. Beta 后合并（依赖 Alpha 的构建配置）
3. Gamma 最后合并（依赖 Beta 的 C API）
```

**推荐策略（更适合三队并行，减少漂移）：**
- 不维护长生命周期 `waveX/*` 分支；每个任务用短分支（feature/*），直接 PR 到 `main`
- `waveX` 只作为 **里程碑标签/里程碑字段**（例如 `wave:1` label + `wave1-done` tag）
- 冻结面（`build.zig`, `include/ghostty.h`）相关 PR 尽量早合并，降低后续冲突成本


#### 3.3.3 冲突热点预警

| 冲突热点 | 涉及团队 | 缓解措施 |
|----------|----------|----------|
| `build.zig` | Alpha + Beta | Alpha 维护，Beta 通过 PR 提需求 |
| `include/ghostty.h` | Beta + Gamma | 接口冻结 + 变更 Review |
| `src/apprt/` | Beta + Gamma | 目录级分工明确 |
| 验收标准 | 全部 | Alpha 统一维护 `verify.sh` |



### 3.4 并行交付机制（让三队真正能“同时跑”）

#### 3.4.1 代码所有权（建议强制）

新增 `CODEOWNERS`（由 Alpha 维护），把目录级责任“变成系统规则”，而不是口头约定：

- `build.zig`, `.github/`, `scripts/`, `docs/` → **Team Alpha**
- `src/renderer/`, `src/font/`, `pkg/` → **Team Beta**
- `macos/` → **Team Gamma**
- `include/ghostty.h` → **Beta + Gamma 共同所有权**
- `src/terminal/`, `src/termio/`, `src/unicode/` → **全员只读（Never Touch Zone）**

**分支保护建议：**
- `main` 开启 Required checks（CI + `./scripts/verify.sh`）
- `build.zig` / `include/ghostty.h` 变更必须由对应 Owner Review
- 禁止直接 push 到 `main`

#### 3.4.2 PR 标签与交付节拍

为了让三队能独立推进、集成可控，所有 PR 统一打标签：

- `team:alpha | team:beta | team:gamma`
- `wave:1 | wave:2 | wave:3`
- `surface:build | surface:c-api | surface:core | surface:frontend | surface:docs`

**集成节拍（推荐）：**
- 每天固定一次 “Integration Window”（由 Alpha 负责合并顺序与回滚）
- 合并策略：只合 **verify.sh 绿** 的 PR；冲突热点（build.zig / ghostty.h）优先早合并、早暴露问题

#### 3.4.3 冻结面变更治理（build.zig / C API）

- `build.zig`：任何结构性调整必须先在 PR 描述里写 *影响面*（会影响谁、需要谁同步），并 @Beta Lead
- `include/ghostty.h`：Wave 1/2 默认冻结；若必须变更：
  1) 先在 `docs/C_API_SURFACE.md` 记录 Proposed change  
  2) Beta+Gamma 双 Review 通过  
  3) 同步更新 Swift 调用方与验证清单

#### 3.4.4 “不等待”的并行任务包（拆分交付）

- **Alpha（Infra）**：工具链锁定、verify/CI、文档骨架、Registry/ADR、PR 模板/标签/Codeowners  
- **Beta（Core）**：删除/隔离清单落地、渲染/字体纯化、跨平台条件清理、pkg 裁决  
- **Gamma（Frontend）**：Xcode/SwiftUI 瘦身、arm64-only、运行时诊断、P0/P1 体验回归

> 关键点：即使依赖尚未交接，团队也要能提交“分析型 PR / 文档型 PR / 脚本型 PR”，保证并行产出不断线。


---

## 4. 并行开发时间线

### 4.1 甘特图概览

```
Wave 1: 能跑 (Days 1-5)
════════════════════════════════════════════════════════════════════

Day:    1         2         3         4         5
        |---------|---------|---------|---------|

Alpha:  ████████████████████████████████████████
        [环境准备] [构建锁定] [脚本完善] [CI部署] [文档]

Beta:   ░░░░░░░░░░████████████████████████████
        [等Alpha] [GTK删除]  [Nix删除] [验证]

Gamma:  ░░░░░░░░░░░░░░░░░░░░████████████████████
        [等Alpha+Beta]      [arm64锁定] [P0验收]

集成:                                   ▲ I1
                                        wave1-done


Wave 2: 纯化 (Days 6-15)
════════════════════════════════════════════════════════════════════

Day:    6    7    8    9    10   11   12   13   14   15
        |----|----|----|----|----|----|----|----|----|

Alpha:  ████████████████░░░░░░░░░░░░░████████████
        [Registry维护]  [支持]      [CI优化][文档]

Beta:   ████████████████████████████████████████
        [OpenGL删除] [FreeType裁决] [跨平台清理] [验证]

Gamma:  ░░░░░░██████████████████████████████████
        [等Beta] [Intel删除] [运行时诊断] [P1验收]

集成:                    ▲ I2                    ▲ I3
                         中期检查                wave2-done


Wave 3: 深度清理 (可选, Days 16+)
════════════════════════════════════════════════════════════════════

        [按需启动，时间灵活]

Alpha:  [Quarantine 最终裁决] [长期维护]
Beta:   [SIMD 收敛] [核心层清理]
Gamma:  [性能优化] [用户体验打磨]
```

### 4.2 详细时间线

#### Wave 1 详细进度（Day 1-5）

| Day | Team Alpha | Team Beta | Team Gamma | 集成检查 |
|-----|------------|-----------|------------|----------|
| **D1** | Fork创建 + 基线验证 | 依赖分析准备 | Xcode分析 | - |
| | 创建 `.zig-version` | `rg` 分析 GTK 引用 | 评估 Intel 代码量 | |
| | 创建 `UPSTREAM_BASE.md` | 制定删除计划 | 制定瘦身计划 | |
| **D2** | build.zig 硬锁 target | GTK 前端删除 (→.graveyard) | 等待 | Alpha→Beta |
| | 创建 `verify_toolchain.sh` | 断开 build.zig 引用 | 同步 build.zig | 依赖交接 |
| **D3** | 完善 `verify.sh` | Nix/Flatpak/Snap 删除 | 等待 | - |
| | 创建 `stress_output.sh` | po/ 删除 | 阅读 C API | |
| **D4** | CI 流水线部署 | 运行 Gate 验证 | Xcode arm64 锁定 | Beta→Gamma |
| | 文档框架建立 | Hard Delete 确认 | 创建 C API 清单 | 依赖交接 |
| **D5** | Registry 初始化 | P0 验收配合 | **P0 完整验收** | **I1: wave1-done** |
| | 协调集成 | 合并 PR | 合并 PR | 打 Tag |

#### Wave 2 详细进度（Day 6-15）

| Day | Team Alpha | Team Beta | Team Gamma | 集成检查 |
|-----|------------|-----------|------------|----------|
| **D6** | Registry 维护 | OpenGL 删除开始 | 等待 | - |
| **D7** | 支持 Beta 构建问题 | OpenGL 删除完成 | Intel 特判分析 | - |
| **D8** | CI 监控 | FreeType 裁决分析 | Intel 删除开始 | - |
| **D9** | 文档更新 | FreeType 验证门槛 | Intel 删除完成 | - |
| **D10** | 中期 Review | FreeType 裁决执行 | 运行时诊断开始 | **I2: 中期** |
| **D11** | 支持工作 | 跨平台条件清理开始 | Rosetta 检测实现 | - |
| **D12** | Quarantine 检查 | 跨平台条件清理中 | macOS 版本检测 | - |
| **D13** | CI 优化 | 跨平台条件清理完成 | P1 验收准备 | - |
| **D14** | 文档完善 | P1 验收配合 | **P1 完整验收** | - |
| **D15** | 协调集成 | 合并 PR | 合并 PR | **I3: wave2-done** |

---

## 5. 集成点与里程碑

### 5.1 里程碑定义

| 里程碑 | 代号 | 触发条件 | 验收标准 | 负责团队 |
|--------|------|----------|----------|----------|
| **M0** | wave1-start | 项目启动 | Fork 创建成功 | Alpha |
| **M1** | wave1-done | W1 完成 | P0 全通过 | 全部 |
| **M2** | wave2-start | W2 启动 | M1 达成 | Alpha |
| **M3** | wave2-mid | W2 中期 | OpenGL 删除完成 | Beta |
| **M4** | wave2-done | W2 完成 | P1 全通过 | 全部 |
| **M5** | wave3-start | W3 启动（可选） | M4 达成 + 2周稳定 | Alpha |
| **M6** | wave3-done | W3 完成 | P2 验证通过 | 全部 |

### 5.2 集成点详细定义

#### I1: Wave 1 集成点 (Day 5)

**触发条件:** 所有团队 Wave 1 PR 就绪

**集成流程:**
```bash
# 1. Alpha 先合并（基础设施）
git checkout main
git merge wave1/alpha --no-ff

# 2. 运行 Gate
./scripts/verify.sh

# 3. Beta 合并（代码删除）
git merge wave1/beta --no-ff
./scripts/verify.sh

# 4. Gamma 合并（前端）
git merge wave1/gamma --no-ff
./scripts/verify.sh

# 5. 打 Tag
git tag -a wave1-done -m "Wave 1 complete - P0 passed"
```

**验收清单:**
- [ ] `zig build -Doptimize=ReleaseFast` 成功
- [ ] `zig build test` 成功
- [ ] `./scripts/verify_toolchain.sh` 成功
- [ ] 应用可启动
- [ ] 中文输入正常
- [ ] Retina 渲染清晰
- [ ] 滚动流畅
- [ ] SSH 可连接

#### I2: Wave 2 中期检查点 (Day 10)

**目的:** 确认方向正确，及时调整

**检查项:**
- [ ] OpenGL 代码完全删除
- [ ] FreeType 裁决完成（Delete 或 Quarantine 确定）
- [ ] Registry 更新及时
- [ ] 无阻塞性问题

#### I3: Wave 2 集成点 (Day 15)

**验收清单 (P1):**
- [ ] P0 所有项仍然通过
- [ ] 分屏功能正常 (Cmd+D)
- [ ] Tab 功能正常 (Cmd+T)
- [ ] 外接显示器渲染正确
- [ ] 8h 运行内存 < 500MB
- [ ] 无 linux/windows/opengl 代码残留
- [ ] Quarantine Registry 无过期条目

---

## 6. 任务分解清单

### 6.1 Team Alpha 任务清单

#### Wave 1 任务 (优先级: P0)

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| A1.0 | 并行开发治理落地（CODEOWNERS + PR模板 + 标签约定） | 2h | - | CODEOWNERS/模板/标签清单 | 主干保护生效；PR 模板可用 |
| A1.1 | Fork 创建与基线验证 | 2h | - | Fork 仓库 | 上游代码完整 |
| A1.2 | 创建 `.zig-version` | 0.5h | A1.1 | 文件 | CI 可读取 |
| A1.3 | 创建 `UPSTREAM_BASE.md` | 1h | A1.1 | 文件 | 格式正确 |
| A1.4 | 创建 `TOOLCHAIN.lock.md` | 1h | A1.1 | 文件 | 版本明确 |
| A1.5 | build.zig 硬锁 target | 3h | A1.2 | 代码 | 非arm64报错 |
| A1.6 | 创建 `verify_toolchain.sh` | 2h | A1.4 | 脚本 | 可执行 |
| A1.7 | 创建 `verify.sh` | 3h | A1.6 | 脚本 | 全流程可跑 |
| A1.8 | 创建 `stress_output.sh` | 1h | - | 脚本 | 压测有效 |
| A1.9 | CI 流水线部署 | 4h | A1.7 | workflow | PR自动触发 |
| A1.10 | 初始化 Quarantine Registry | 1h | - | 文件 | 格式正确 |
| A1.11 | 创建 `REMOVED_FEATURES.md` | 1h | - | 文件 | 模板就绪 |
| A1.12 | Wave 1 集成协调 | 2h | 全部 | 集成完成 | wave1-done |

**Wave 1 总估时: ~21.5h (约3天)**

#### Wave 2 任务 (优先级: P1)

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| A2.1 | Registry 持续维护 | 4h | A1.10 | 更新记录 | 无过期条目 |
| A2.2 | CI 问题支持 | 4h | A1.9 | 问题解决 | CI稳定绿色 |
| A2.3 | 创建 `verify_fonts.sh` | 2h | - | 脚本 | 字体验证 |
| A2.4 | 文档完善 | 4h | - | 文档更新 | 完整准确 |
| A2.5 | CI 性能优化 | 3h | A2.2 | 配置优化 | 构建加速 |
| A2.6 | Wave 2 集成协调 | 3h | 全部 | 集成完成 | wave2-done |

**Wave 2 总估时: ~20h (约4天)**

---

### 6.2 Team Beta 任务清单

#### Wave 1 任务 (优先级: P0)

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| B1.1 | GTK 引用分析 | 2h | - | 分析报告 | 依赖图清晰 |
| B1.2 | GTK 前端删除 | 4h | A1.5 | .graveyard | 无编译引用 |
| B1.3 | build.zig GTK 入口删除 | 2h | B1.2 | 代码修改 | 编译通过 |
| B1.4 | embedded 前端删除 | 2h | B1.3 | .graveyard | 无编译引用 |
| B1.5 | Nix 目录删除 | 1h | - | .graveyard | 无依赖 |
| B1.6 | Flatpak 目录删除 | 0.5h | - | .graveyard | 无依赖 |
| B1.7 | Snap 目录删除 | 0.5h | - | .graveyard | 无依赖 |
| B1.8 | po/ 目录删除 | 0.5h | - | .graveyard | 无依赖 |
| B1.9 | pkg/fontconfig 分析 | 1h | - | 分析结果 | 可删确认 |
| B1.10 | pkg/gtk4-layer-shell 删除 | 1h | B1.2 | 删除完成 | 无引用 |
| B1.11 | Gate 验证执行 | 2h | 全部 | 验证通过 | verify.sh 绿 |
| B1.12 | Hard Delete 确认 | 1h | B1.11 | 真删除 | .graveyard 清空 |
| B1.13 | RF 记录更新 | 1h | B1.12 | 文档 | 记录完整 |

**Wave 1 总估时: ~18.5h (约3天)**

#### Wave 2 任务 (优先级: P1)

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| B2.1 | OpenGL 引用分析 | 2h | - | 分析报告 | 依赖图清晰 |
| B2.2 | OpenGL.zig 删除 | 3h | B2.1 | .graveyard | 无编译引用 |
| B2.3 | opengl/ 目录删除 | 2h | B2.2 | .graveyard | 无残留 |
| B2.4 | renderer 入口纯化 | 2h | B2.3 | 代码修改 | Metal only |
| B2.5 | FreeType 引用分析 | 2h | - | 分析报告 | 裁决依据 |
| B2.6 | FreeType 门槛验证 | 4h | B2.5 | 验证结果 | 通过/失败 |
| B2.7 | FreeType 裁决执行 | 3h | B2.6 | Delete/Q | 状态明确 |
| B2.8 | 跨平台条件分析 | 3h | - | 清单 | 位置明确 |
| B2.9 | 跨平台条件清理 | 8h | B2.8 | 代码修改 | 无残留 |
| B2.10 | pkg/freetype 处理 | 2h | B2.7 | 删除/隔离 | 状态明确 |
| B2.11 | Gate 验证执行 | 2h | 全部 | 验证通过 | verify.sh 绿 |
| B2.12 | RF 记录更新 | 2h | B2.11 | 文档 | 记录完整 |

**Wave 2 总估时: ~35h (约7天)**

---

### 6.3 Team Gamma 任务清单

#### Wave 1 任务 (优先级: P0)

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| G1.1 | Xcode 项目分析 | 2h | - | 分析报告 | 架构清晰 |
| G1.2 | Intel 代码量评估 | 1h | G1.1 | 评估结果 | 工作量明确 |
| G1.3 | C API 清单创建 | 3h | - | 文档 | 分类完整 |
| G1.4 | Xcode target arm64 锁定 | 2h | A1.5 | 配置修改 | 无x86构建 |
| G1.5 | P0 验收执行 | 4h | B1.11 | 验收报告 | 全绿 |
| G1.6 | 中文输入验证 | 1h | G1.5 | 验证通过 | 输入正常 |
| G1.7 | 基础功能回归 | 2h | G1.5 | 回归通过 | 功能正常 |

**Wave 1 总估时: ~15h (约2天)**

#### Wave 2 任务 (优先级: P1)

| ID | 任务 | 估时 | 前置 | 交付物 | 验收标准 |
|----|------|------|------|--------|----------|
| G2.1 | Intel 特判代码定位 | 2h | G1.1 | 代码清单 | 位置明确 |
| G2.2 | Intel 特判删除 | 4h | G2.1 | 代码修改 | 无x86路径 |
| G2.3 | Rosetta 2 检测实现 | 3h | - | 功能代码 | 检测有效 |
| G2.4 | macOS 版本检测实现 | 2h | - | 功能代码 | 检测有效 |
| G2.5 | 运行时诊断集成 | 2h | G2.3,G2.4 | 集成完成 | 启动检测 |
| G2.6 | 分屏/Tab 回归测试 | 2h | B2.11 | 测试通过 | 功能正常 |
| G2.7 | 外接显示器测试 | 1h | B2.11 | 测试通过 | 渲染正确 |
| G2.8 | 8h 运行稳定性测试 | 8h | B2.11 | 测试报告 | 内存<500MB |
| G2.9 | P1 完整验收 | 3h | 全部 | 验收报告 | 全绿 |
| G2.10 | 用户体验回归 | 2h | G2.9 | 回归通过 | 体验正常 |

**Wave 2 总估时: ~29h (约6天)**

---

## 7. 协作流程与沟通机制

### 7.1 日常协作流程

#### 7.1.1 每日站会 (15分钟)

**时间:** 每天固定时间（建议上午）

**格式:**
```
1. Alpha 报告（3分钟）
   - 昨日完成
   - 今日计划
   - 阻塞问题

2. Beta 报告（3分钟）
   - 同上

3. Gamma 报告（3分钟）
   - 同上

4. 跨团队协调（6分钟）
   - 接口变更通知
   - 依赖交接确认
   - 问题升级
```

#### 7.1.2 代码审查流程

**PR 创建规范:**
```markdown
## PR 标题格式
[Team][Wave] 简短描述

示例:
[Alpha][W1] Add build.zig target lock
[Beta][W1] Remove GTK frontend
[Gamma][W2] Implement Rosetta detection

## PR 描述模板
### 变更内容
- 具体变更点1
- 具体变更点2

### 影响范围
- 影响的模块
- 影响的团队

### 测试情况
- [ ] verify.sh 通过
- [ ] 手动测试项

### 关联任务
- 任务ID: A1.5 / B1.2 / G2.3
```

**Review 规则:**
| PR 类型 | 必需 Reviewer | 可选 Reviewer |
|---------|---------------|---------------|
| build.zig 变更 | Alpha Lead | Beta Lead |
| C API 变更 | Beta Lead + Gamma Lead | - |
| 删除操作 | 同团队 + Alpha | - |
| 普通变更 | 同团队 1人 | - |

#### 7.1.3 集成合并流程

```
1. 各团队在自己分支完成开发
2. 创建 PR 到 main
3. 触发 CI 验证
4. Code Review 通过
5. Alpha 协调合并顺序
6. 按顺序合并（Alpha → Beta → Gamma）
7. 每次合并后运行 verify.sh
8. 全部通过后打 Tag
```

### 7.2 沟通渠道

| 渠道 | 用途 | 响应时间 |
|------|------|----------|
| **Slack/Discord #ghostty-m2** | 日常沟通、快速问答 | 2小时内 |
| **GitHub Issues** | Bug 报告、任务追踪 | 24小时内 |
| **GitHub Discussions** | 技术讨论、方案评审 | 48小时内 |
| **每日站会** | 进度同步、问题升级 | 即时 |
| **周会 (每周五)** | 回顾、规划、风险评估 | - |

### 7.3 依赖交接协议

#### 7.3.1 Alpha → Beta 交接

**触发条件:** build.zig 硬锁完成

**交接内容:**
- [ ] `.zig-version` 文件就绪
- [ ] `verify_toolchain.sh` 可执行
- [ ] build.zig target 锁定生效
- [ ] CI 基础流水线可用

**确认方式:** Beta Lead 在 Slack 确认收到

#### 7.3.2 Beta → Gamma 交接

**触发条件:** 每次代码删除完成

**交接内容:**
- [ ] C API 变更说明（如有）
- [ ] 构建方式变更说明（如有）
- [ ] 已知问题列表

**确认方式:** Gamma Lead 在 Slack 确认收到

### 7.4 问题升级机制

```
Level 1: 团队内解决（1-2小时）
    ↓ 无法解决
Level 2: 跨团队协调（站会或即时沟通）
    ↓ 无法解决
Level 3: 技术负责人介入（4小时内）
    ↓ 无法解决
Level 4: 项目暂停，全员会议
```

---

## 8. 风险识别与缓解

### 8.1 风险矩阵

| ID | 风险描述 | 影响 | 概率 | 风险等级 | 责任团队 | 缓解措施 |
|----|----------|------|------|----------|----------|----------|
| R1 | 团队间接口变更导致集成失败 | 高 | 中 | **高** | 全部 | 接口冻结 + Review |
| R2 | 删除代码后隐性依赖暴露 | 高 | 中 | **高** | Beta | Gate验证 + .graveyard |
| R3 | CI 流水线不稳定 | 中 | 中 | **中** | Alpha | 冗余配置 + 监控 |
| R4 | C API 变更影响 Swift 前端 | 高 | 低 | **中** | Beta+Gamma | 接口冻结 + 双方Review |
| R5 | 关键人员请假 | 中 | 中 | **中** | 全部 | 知识共享 + 文档 |
| R6 | 上游突发安全更新 | 中 | 低 | **低** | Alpha | 监控上游 + 快速响应 |
| R7 | 合并冲突频繁 | 低 | 中 | **低** | 全部 | 目录隔离 + 小PR |

### 8.2 高风险项缓解详情

#### R1: 接口变更风险

**缓解措施:**
1. C API 在 Wave 1/2 严格冻结
2. build.zig 变更需 Alpha+Beta 双重 Review
3. 接口变更需提前 1 天通知

**应急预案:**
- 回滚到上一个稳定 Tag
- 紧急站会协调

#### R2: 隐性依赖风险

**缓解措施:**
1. 删除前必须 `rg` 分析
2. 先迁入 `.graveyard` 再验证
3. Gate 验证必须通过才能真删

**应急预案:**
- 从 `.graveyard` 恢复
- 回滚到 wave-start Tag

### 8.3 回滚策略

| 回滚级别 | 触发条件 | 操作 | 恢复时间 |
|----------|----------|------|----------|
| **L1: 单PR回滚** | PR引入bug | `git revert <commit>` | 10分钟 |
| **L2: 单团队回滚** | 团队整体方向错误 | 回到团队分支起点 | 30分钟 |
| **L3: Wave回滚** | 集成失败无法修复 | `git reset --hard wave-start` | 1小时 |
| **L4: 完全回滚** | 项目方向严重偏离 | 重新 Fork 上游 | 半天 |

---

## 9. 附录

### 9.1 团队职责速查表

| 职责 | Alpha | Beta | Gamma |
|------|:-----:|:----:|:-----:|
| build.zig 维护 | ✅ | 🔵 | - |
| CI/CD 维护 | ✅ | - | - |
| 验证脚本 | ✅ | - | - |
| 文档维护 | ✅ | 🔵 | 🔵 |
| Zig 代码删除 | - | ✅ | - |
| 渲染层瘦身 | - | ✅ | - |
| 字体层瘦身 | - | ✅ | - |
| pkg 依赖管理 | - | ✅ | - |
| Swift 前端 | - | - | ✅ |
| C API 管理 | - | ✅ | ✅ |
| Xcode 配置 | - | - | ✅ |
| 用户体验验证 | - | - | ✅ |
| Registry 维护 | ✅ | 🔵 | 🔵 |

✅ = 主要负责  🔵 = 参与/贡献

### 9.2 关键命令速查

```bash
# 验收全流程
./scripts/verify.sh

# 单独验证工具链
./scripts/verify_toolchain.sh

# 构建发布版
zig build -Doptimize=ReleaseFast

# 运行测试
zig build test

# 查找跨平台代码
rg "linux|windows|gtk|opengl" src/

# 检查文件引用
rg "@import.*<filename>" src/

# 创建 Wave Tag
git tag -a wave1-done -m "Wave 1 complete"
```

### 9.3 文档索引

| 文档 | 路径 | 用途 |
|------|------|------|
| 项目规格说明 | `docs/GHOSTTY_M2_SPEC_v1.0.1.md` | 权威规格 |
| 并行开发架构 | `docs/PARALLEL_DEV_ARCHITECTURE.md` | 本文档 |
| 上游基线 | `UPSTREAM_BASE.md` | 基线锁定 |
| 工具链锁定 | `TOOLCHAIN.lock.md` | 版本锁定 |
| Quarantine登记 | `docs/QUARANTINE_REGISTRY.md` | 隔离管理 |
| 删除功能记录 | `REMOVED_FEATURES.md` | 删除追踪 |
| C API清单 | `docs/C_API_SURFACE.md` | 接口管理 |
| ADR目录 | `docs/adr/` | 决策记录 |

---

## 变更日志

| 版本 | 日期 | 变更内容 |
|------|------|----------|
| 1.0.0 | 2026-01-10 | 初版，基于 SPEC v1.0.1 |
| 1.1.0 | 2026-01-10 | 强化“三团队并行交付”合同：CODEOWNERS/标签/集成节拍/冻结面治理 |

---

*本文档定义了 ghostty-m2 项目的并行开发架构，为三个开发团队提供协作指南。*

