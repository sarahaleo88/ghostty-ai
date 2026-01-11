# Ghostty M2 项目规格说明书
# Project Specification: ghostty-m2

**版本 / Version:** 1.0.1  
**日期 / Date:** 2026-01-10  
**状态 / Status:** 已批准 / Approved  

---

## 目录 / Table of Contents

- [Ghostty M2 项目规格说明书](#ghostty-m2-项目规格说明书)
- [Project Specification: ghostty-m2](#project-specification-ghostty-m2)
  - [目录 / Table of Contents](#目录--table-of-contents)
  - [1. 执行摘要 / Executive Summary](#1-执行摘要--executive-summary)
    - [项目概述 / Project Overview](#项目概述--project-overview)
    - [核心动机 / Core Motivation](#核心动机--core-motivation)
    - [非目标 / Non-Goals](#非目标--non-goals)
  - [2. 项目定义 / Project Definition](#2-项目定义--project-definition)
    - [2.1 上游基线锁定 / Upstream Baseline Lock](#21-上游基线锁定--upstream-baseline-lock)
    - [2.2 工具链锁定 / Toolchain Lock](#22-工具链锁定--toolchain-lock)
  - [3. 硬边界与范围 / Hard Boundaries \& Scope](#3-硬边界与范围--hard-boundaries--scope)
    - [目标平台 / Target Platform](#目标平台--target-platform)
    - [范围内 / In Scope](#范围内--in-scope)
    - [范围外 / Out of Scope](#范围外--out-of-scope)
  - [4. 核心原则 / Core Principles](#4-核心原则--core-principles)
    - [铁律 1：CI Always Green](#铁律-1ci-always-green)
    - [铁律 2：Uncertainty → Verification Gate](#铁律-2uncertainty--verification-gate)
    - [风险模型](#风险模型)
  - [5. 架构决策 / Architecture Decisions](#5-架构决策--architecture-decisions)
    - [5.1 渲染层](#51-渲染层)
    - [5.2 字体层](#52-字体层)
    - [5.3 窗口/输入层](#53-窗口输入层)
  - [6. 代码边界分类 / Code Boundary Classification](#6-代码边界分类--code-boundary-classification)
    - [6.1 Hard Delete（直接物理删除）](#61-hard-delete直接物理删除)
    - [6.2 Quarantine（隔离观察）](#62-quarantine隔离观察)
    - [6.3 Never Touch（禁止改动）](#63-never-touch禁止改动)
  - [7. 关键依赖裁决 / Key Dependency Decisions](#7-关键依赖裁决--key-dependency-decisions)
    - [7.1 HarfBuzz：默认保留](#71-harfbuzz默认保留)
    - [7.2 FreeType：Quarantine 候选](#72-freetypequarantine-候选)
    - [7.3 SIMD/Highway：Wave 3 处理](#73-simdhighwaywave-3-处理)
  - [8. 构建系统 / Build System](#8-构建系统--build-system)
    - [8.1 目标改造](#81-目标改造)
    - [8.2 删除项](#82-删除项)
    - [8.3 保留项](#83-保留项)
  - [9. 验收标准 / Acceptance Criteria](#9-验收标准--acceptance-criteria)
    - [9.1 P0：Wave 1 阻断项（必须全部通过）](#91-p0wave-1-阻断项必须全部通过)
    - [9.2 P1：Wave 2 阻断项](#92-p1wave-2-阻断项)
    - [9.3 P2：Wave 3 可选验证](#93-p2wave-3-可选验证)
  - [10. 功能矩阵 / Feature Matrix](#10-功能矩阵--feature-matrix)
  - [11. 执行计划 / Execution Plan](#11-执行计划--execution-plan)
    - [11.1 Wave 1：能跑（预计 3-5 天）](#111-wave-1能跑预计-3-5-天)
    - [11.2 Wave 2：纯化（预计 1-2 周）](#112-wave-2纯化预计-1-2-周)
    - [11.3 Wave 3：深度清理（可选，时间自定）](#113-wave-3深度清理可选时间自定)
    - [11.4 检查点 Tags](#114-检查点-tags)
  - [12. 前端层处理 / Frontend Layer](#12-前端层处理--frontend-layer)
    - [12.1 Swift/macOS 前端瘦身策略](#121-swiftmacos-前端瘦身策略)
    - [12.2 C API 管理](#122-c-api-管理)
  - [13. 配置系统 / Configuration System](#13-配置系统--configuration-system)
    - [13.1 未知配置键处理](#131-未知配置键处理)
    - [13.2 配置代码处理](#132-配置代码处理)
  - [14. 文档策略 / Documentation Strategy](#14-文档策略--documentation-strategy)
    - [14.1 文档处理矩阵](#141-文档处理矩阵)
    - [14.2 新增文档](#142-新增文档)
    - [14.3 代码注释策略](#143-代码注释策略)
  - [15. 错误处理 / Error Handling](#15-错误处理--error-handling)
    - [15.1 平台检查错误信息](#151-平台检查错误信息)
    - [15.2 运行时诊断](#152-运行时诊断)
  - [16. 版本与发布 / Versioning \& Release](#16-版本与发布--versioning--release)
    - [16.1 版本号策略](#161-版本号策略)
    - [16.2 发布形式](#162-发布形式)
  - [17. 上游策略 / Upstream Strategy](#17-上游策略--upstream-strategy)
    - [17.1 同步策略](#171-同步策略)
    - [17.2 同步流程](#172-同步流程)
  - [18. 风险管理 / Risk Management](#18-风险管理--risk-management)
    - [18.1 风险登记表](#181-风险登记表)
    - [18.2 回滚策略](#182-回滚策略)
  - [19. 附录 / Appendices](#19-附录--appendices)
    - [19.1 常用命令速查](#191-常用命令速查)
    - [19.2 验收脚本模板](#192-验收脚本模板)
    - [19.3 测试处理规则](#193-测试处理规则)
    - [19.4 CI 配置模板](#194-ci-配置模板)
  - [变更日志 / Changelog](#变更日志--changelog)
  - [批准签署 / Approval](#批准签署--approval)

---

## 1. 执行摘要 / Executive Summary

### 项目概述 / Project Overview

**ghostty-m2** 是基于 [Ghostty](https://github.com/ghostty-org/ghostty) 终端模拟器的个人瘦身 Fork，专为 macOS Apple Silicon 平台优化。

**ghostty-m2** is a personal slimmed-down fork of the [Ghostty](https://github.com/ghostty-org/ghostty) terminal emulator, exclusively optimized for macOS Apple Silicon.

### 核心动机 / Core Motivation

| 动机 | 说明 |
|------|------|
| **瘦身聚焦** | 移除跨平台代码，降低认知复杂度 |
| **个人使用** | 作为日常主力终端 |
| **学习项目** | 深入理解巨型 Zig 项目架构 |
| **作品集** | 展示代码组织与工程能力 |

### 非目标 / Non-Goals

- ❌ 不追求性能基准提升（当前已足够快）
- ❌ 不引入 AI 功能（另起仓库）
- ❌ 不改变终端核心语义
- ❌ 不支持 Intel Mac / Linux / Windows

---

## 2. 项目定义 / Project Definition

| 属性 | 值 |
|------|-----|
| **项目名称** | ghostty-m2 |
| **应用名称** | Ghostty M2 |
| **仓库位置** | 个人 GitHub（公开） |
| **许可证** | MIT（继承上游） |
| **接受贡献** | 是（best-effort，以 Contract 为准） |
| **README 语言** | 英文为主 + 中文补充 |

---


### 2.1 上游基线锁定 / Upstream Baseline Lock

**目的：** 消除“到底基于哪个上游状态”的歧义，保证重构可复现、可定位、可回滚。

**铁律：**
- 主分支必须存在 `UPSTREAM_BASE.md`，它是上游基线的 **唯一真相（Single Source of Truth）**。
- 任何“同步/切换上游基线”（tag/commit 变化）必须同时提交：
  - `UPSTREAM_BASE.md` 更新（含 commit SHA）
  - 1 条 ADR（或在 PR 描述中提供等价证据链：为什么同步、影响范围、回滚点）
- 未更新基线文件的 PR **不可合并**（CI 需检查）。

**`UPSTREAM_BASE.md` 模板：**
```text
Upstream: https://github.com/ghostty-org/ghostty
Pinned tag: <optional>
Pinned commit: <40-char sha>
Pinned on: YYYY-MM-DD
Notes: why pinned / major divergences / rollback tag
```

### 2.2 工具链锁定 / Toolchain Lock

**目的：** 把“能不能构建/能不能复现”从经验变成合同：CI、本地、未来贡献者使用同一套工具链口径。

**锁定策略：**
- `.zig-version`：Zig 版本唯一真相；CI 与本地必须从这里读取。
- `TOOLCHAIN.lock.md`：记录 Xcode / macOS / SDK / 最低支持版本等约束（定位渲染/字体问题必需）。
- `scripts/verify_toolchain.sh`：所有验收入口（`scripts/verify.sh`、CI）第一步执行，失败即退出。

**最低要求（建议默认）：**
| 组件 | 锁定方式 | 备注 |
|------|----------|------|
| Zig | `.zig-version` | 必须与 CI 一致 |
| Xcode | `TOOLCHAIN.lock.md` | 写明 `Xcode <major.minor>` |
| macOS | `TOOLCHAIN.lock.md` | 明确 `Minimum macOS`（运行时检查使用） |
| macOS SDK | `TOOLCHAIN.lock.md` | 由 Xcode/CLT 决定，写入用于复现 |


## 3. 硬边界与范围 / Hard Boundaries & Scope

### 目标平台 / Target Platform

```
Architecture:  aarch64 (ARM64)
OS:            macOS
Min Version:   跟随 fork 基准 commit 的上游 deployment target
Chips:         Apple M1 / M2 / M3 系列
```

### 范围内 / In Scope

- ✅ 代码瘦身与架构收敛
- ✅ macOS Apple Silicon 独占优化
- ✅ 保持终端核心功能完整
- ✅ Metal 渲染 + CoreText 字体

### 范围外 / Out of Scope

- ❌ Intel (x86_64) 支持
- ❌ Linux / Windows 支持
- ❌ iOS / Catalyst 支持
- ❌ AI 功能集成
- ❌ 核心终端语义变更

---

## 4. 核心原则 / Core Principles

### 铁律 1：CI Always Green

> 主分支/PR 不允许常驻红灯。删除代码后测试失败 = 阻断合并。

### 铁律 2：Uncertainty → Verification Gate

> 凡是"可能隐性耦合"的删除，必须先过验证门槛再动刀。不做基于假设的删除。

**验证门槛定义：**
1. 明确的检查命令（可复现）
2. 明确的通过标准（非主观）
3. 明确的回滚方式（可逆）

### 风险模型

```
主干：Gate-first（门槛派）
辅助：RG-first（验证为门槛的证据收集）
拒绝：Clean-first（基于假设的大删）
```

---

## 5. 架构决策 / Architecture Decisions

### 5.1 渲染层

| 决策 | 说明 |
|------|------|
| **渲染后端** | Metal only（删除 OpenGL） |
| **GPU 策略** | 利用 Apple Silicon UMA 统一内存架构 |
| **目标帧率** | 保持 120fps 能力 |

### 5.2 字体层

| 决策 | 说明 |
|------|------|
| **字体后端** | CoreText only（删除 FreeType 路径） |
| **整形引擎** | HarfBuzz 默认保留（待验证可选） |
| **支持特性** | CJK、Emoji、连字、变体选择器 |

### 5.3 窗口/输入层

| 决策 | 说明 |
|------|------|
| **窗口框架** | 原生 macOS（SwiftUI/AppKit） |
| **输入处理** | macOS 原生（删除 X11/Wayland） |
| **事件循环** | macOS RunLoop + GCD |

---

## 6. 代码边界分类 / Code Boundary Classification

### 6.1 Hard Delete（直接物理删除）

**定义：** 存在价值 = "让其他平台跑起来"，且 macOS 构建链路 100% 不依赖

**执行流程（必须按顺序，且每一步都可回滚）：**
```bash
# 0) 约束：禁止直接 rm -rf（必须可审计、可回滚）
#    推荐：每个 <target> 独立提交/PR，回滚粒度最小化

# 1) 证据链：确认无编译/运行时依赖（不确定 → 进入 Quarantine）
rg "@import\(.*<target>" src/ || true
rg "<target>" build.zig src/ || true

# 2) 迁入墓地：保持历史 + 立即断裂引用
mkdir -p .graveyard
git mv <target> .graveyard/<target>

# 3) 断开构建链路：在 build.zig / 注册表中删除或注释所有入口
#    目标：zig build 的 build graph 不再触达该目标

# 4) Gate：必须通过验收脚本（失败 → 回滚）
./scripts/verify.sh

# 5) 记录删除（RF-ID）：REMOVED_FEATURES.md +（必要时）ADR
#    记录：目标、原因、证据、回滚 tag、替代路径（若有）

# 6) 真正删除（Hard Delete）
git rm -r .graveyard/<target>
git commit -m "prune(hard): remove <target> - <reason>"
```

**预批准清单：**

| 目标 | 类型 | 验证状态 |
|------|------|----------|
| `src/apprt/gtk/` | GTK 前端 | 待验证 |
| `src/apprt/embedded/` | 嵌入式前端 | 待验证 |
| `src/renderer/OpenGL.zig` | OpenGL 渲染 | 待验证 |
| `src/renderer/opengl/` | OpenGL 实现 | 待验证 |
| `nix/` | Nix 构建 | 待验证 |
| `flatpak/` | Flatpak 打包 | 待验证 |
| `snap/` | Snap 打包 | 待验证 |
| `po/` | 国际化翻译 | 待验证 |
| `pkg/fontconfig/` | Linux 字体配置 | 待验证 |
| `pkg/gtk4-layer-shell/` | GTK 层 | 待验证 |


### 6.2 Quarantine（隔离观察）

**定义：** 不确定是否需要，先断开编译链路，观察后决定（避免“凭感觉 Hard Delete”）。

**规则：**
- 在 build.zig 中注释/移除入口（不是删除源码）
- 添加标记：`// QUARANTINE: <reason> | <date> | <Q-ID>`
- **连续 5 个 tag 未启用 → 必须裁决**：迁入 `.graveyard/`（走 Hard Delete 流程）或正式删除

**Tag 定义（用于“连续 5 个 tag”计数）：**
- 指 **本仓库 `main` 分支上的 Git tag**（包含 `waveX-*`、`release-v*` 等）。
- “未启用”判定：在该 tag 对应版本中，该模块/依赖 **不在 build graph 中**（例如 build.zig 中入口仍处于注释/未注册状态）。

**Quarantine 登记表位置：** `docs/QUARANTINE_REGISTRY.md`

**登记表字段（必须）：**

| Q-ID | Path/Module | Reason | Introduced Tag | Owner | Last Enabled Tag | Decision Due Tag | Status | Evidence/Notes |
|------|-------------|--------|----------------|-------|------------------|------------------|--------|----------------|


### 6.3 Never Touch（禁止改动）

**定义：** Wave 1/2 期间不做任何语义性修改

**保护范围：**
```
src/terminal/       # VT 状态机、序列解析
src/termio/         # PTY、IO 处理
src/unicode/        # Unicode 处理
```

**仅允许：**
- 修编译错误
- 修死引用
- 补 macOS 必需行为（必须有回归验证）

**解锁条件：** Wave 3 + 深入理解 + 回归测试覆盖

---

## 7. 关键依赖裁决 / Key Dependency Decisions

### 7.1 HarfBuzz：默认保留

**策略：** 按 Tier-0 依赖处理，保留并参与构建

**进入 Quarantine 的门槛（3/3 必须全过）：**

| 门槛 | 验证方法 | 通过标准 |
|------|----------|----------|
| 构建开关 | `zig build -Dno_harfbuzz=true` | 编译+链接+启动成功 |
| 字体回归 | `./scripts/verify_fonts.sh` | CJK/emoji/连字/变体全部正确 |
| 性能对比 | `./scripts/bench_render.sh` | 无明显退化（<10%） |

**当前状态：** 保留（未尝试 Quarantine）

### 7.2 FreeType：Quarantine 候选

**策略：** macOS 使用 CoreText，FreeType 理论上不需要

**验证门槛：**
```bash
# 检查 macOS 路径是否引用 FreeType
rg "freetype|FreeType" src/font/

# 检查 build.zig 中 macOS 是否链接
rg "freetype" build.zig | grep -v "linux\|windows"
```

**当前状态：** 待验证

### 7.3 SIMD/Highway：Wave 3 处理

**策略：** Wave 1/2 不动，Wave 3 才收敛

**Wave 3 动作：**
1. 构建层硬锁 arm64
2. 证明 x86 分支不参与 arm64 编译后，删除

---

## 8. 构建系统 / Build System

### 8.1 目标改造

```zig
// build.zig 开头硬锁
const required_target = std.Target.Query{
    .os_tag = .macos,
    .cpu_arch = .aarch64,
};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{
        .default_target = required_target,
    });

    // 硬性检查
    if (target.result.os.tag != .macos or
        target.result.cpu.arch != .aarch64) {
        std.log.err("This fork only supports macOS Apple Silicon", .{});
        std.process.exit(1);
    }
}
```

### 8.2 删除项

| 删除项 | 原因 |
|--------|------|
| iOS target 处理 | 不需要 |
| Linux target 处理 | 不需要 |
| Windows target 处理 | 不需要 |
| Universal binary (lipo) | 只要 arm64 |
| 交叉编译矩阵 | 不需要 |

### 8.3 保留项

| 保留项 | 原因 |
|--------|------|
| Step 组织结构 | 学习价值 |
| 模块化函数 | 可读性 |
| 测试构建逻辑 | 需要运行测试 |
| 产物输出结构 | 保持兼容 |

---

## 9. 验收标准 / Acceptance Criteria

### 9.1 P0：Wave 1 阻断项（必须全部通过）

**验收入口（建议）：** 以 `./scripts/verify.sh` 为唯一入口（CI 与本地一致），单项命令只用于排障。

| 检查项 | 验证方法 | 通过标准 |
|--------|----------|----------|
| 编译通过 | `zig build -Doptimize=ReleaseFast` | exit 0 |
| 测试通过 | `zig build test` | exit 0 |
| 工具链一致性 | `./scripts/verify_toolchain.sh` | exit 0 |
| 应用启动 | `open zig-out/bin/Ghostty.app` | 窗口出现 |
| 英文输入 | 输入 `ls -la` | 正确显示 |
| **中文输入** | 输入"测试中文" | 正确显示 |
| Retina 渲染 | 目视检查 | 清晰无模糊 |
| 滚动测试 | `seq 1 1000` | 流畅无卡顿 |
| SSH 连接 | `ssh localhost` | 能连接 |
| 大量输出 | `./scripts/stress_output.sh` | 不卡死 |

### 9.2 P1：Wave 2 阻断项

| 检查项 | 验证方法 | 通过标准 |
|--------|----------|----------|
| P0 全通过 | `./scripts/verify.sh` | 全绿 |
| 分屏功能 | Cmd+D | 正常分屏 |
| Tab 功能 | Cmd+T | 正常新建 |
| 外接显示器 | 不同 DPI 显示器 | 正确渲染 |
| 8h 运行 | 监控内存占用 | < 500MB |

### 9.3 P2：Wave 3 可选验证

| 检查项 | 说明 |
|--------|------|
| Kitty 图形协议 | 终端内显示图片 |
| 极端字体 | Nerd Font 全套图标 |
| 极端输出 | 1GB 日志压测 |

---

## 10. 功能矩阵 / Feature Matrix

| 功能 | 决策 | 理由 |
|------|------|------|
| 基础终端仿真 | ✅ 必保 | 核心功能 |
| Metal 渲染 | ✅ 必保 | M2 性能基础 |
| 分屏/Tab | ✅ 必保 | 日常高频使用 |
| Shell Integration | ✅ 必保 | 体验提升 |
| 主题/配色 | ✅ 必保 | 个性化需求 |
| 自定义快捷键 | ✅ 必保 | 效率需求 |
| Inspector | ✅ 必保 | 学习调试工具 |
| Kitty 图形协议 | ⏸️ 延后 | 先不动，用到再说 |
| i18n 国际化 | ❌ 删除 | 自用不需要 |
| Sentry 崩溃报告 | ❌ 删除 | 自用不需要 |
| 自动更新检查 | ❌ 删除 | 自己控制版本 |

---

## 11. 执行计划 / Execution Plan

### 11.1 Wave 1：能跑（预计 3-5 天）

**目标：** 低风险删除，确保 macOS 可编译运行

**时间线：**
```
Day 1: 环境准备 + Fork 创建 + 基线验证
Day 2-3: Hard Delete（GTK/X11/Nix/Flatpak/Snap）
Day 4: build.zig 硬锁目标架构
Day 5: P0 验收 + wave1-done Tag
```

**执行清单：**
```bash
# Hard Delete 候选：先迁入 .graveyard（保留证据链 + 便于回滚）
mkdir -p .graveyard

git mv src/apprt/gtk .graveyard/src/apprt/gtk
git mv src/apprt/embedded .graveyard/src/apprt/embedded
git mv nix .graveyard/nix
git mv flatpak .graveyard/flatpak
git mv snap .graveyard/snap
git mv po .graveyard/po

# 从 build.zig / 相关注册表中断开引用（否则构建会继续把它们拉进来）
# - 删除/注释 GTK backend、X11/Wayland 目标、Nix packaging steps 等入口

# Quarantine（只断开编译链路，不迁坟）
# - pkg/freetype
# - pkg/fontconfig
# - src/renderer/OpenGL.zig

# build.zig 硬锁 target（仅允许 aarch64-macos）
# 目标：任何非 macOS/arm64 目标在 configure 阶段直接报错

# Gate：必须先通过验收脚本，再进行真正删除
./scripts/verify.sh

# 真正删除（Hard Delete）
git rm -r .graveyard/src/apprt/gtk \
          .graveyard/src/apprt/embedded \
          .graveyard/nix \
          .graveyard/flatpak \
          .graveyard/snap \
          .graveyard/po
```

### 11.2 Wave 2：纯化（预计 1-2 周）

**目标：** macOS 路径成为唯一路径（不再存在“兼容其他平台”的分支结构）。

**执行清单：**
- 渲染层 Metal only（删除/迁坟 OpenGL 相关入口与实现）
- 字体层 CoreText only（完成 FreeType 的裁决：Hard Delete 或长期 Quarantine）
- Swift 前端 arm64 only（删除 Intel 特判与 universal 产物逻辑）
- Quarantine 毕业检查（到期必裁决，更新 Registry）

**完成定义（DoD，满足才允许 wave2-done）：**
- `./scripts/verify.sh` 通过（含 build/test/stress + toolchain 检查）
- build.zig 目标矩阵只剩 **一个**：`aarch64-macos`（不再出现 linux/windows/iOS/Simulator 等 target 分支）
- `src/` 与 `macos/` 中不再残留跨平台后门（允许存在于 docs/adr/ 或 quarantine 注释中）：
  - `rg -n "linux|windows|x11|wayland|gtk|win32|opengl|vulkan" src macos src/build || true` 输出为 0（或白名单文件集合）
- `docs/QUARANTINE_REGISTRY.md` 中所有条目都有 Owner 与 Decision Due Tag，且无过期未裁决条目


### 11.3 Wave 3：深度清理（可选，时间自定）

**前提条件：**
- Wave 2 完成且稳定使用 2 周+
- 已深入理解要清理的模块
- 有足够的回归测试覆盖

**执行内容：**
- 核心层散落条件分支清理
- SIMD 层 arm64 收敛
- 长期 Quarantine 包的最终处置

### 11.4 检查点 Tags

```bash
git tag -a wave1-start -m "Before Wave 1"
git tag -a wave1-done -m "Wave 1 complete"
git tag -a wave2-start -m "Before Wave 2"
git tag -a wave2-done -m "Wave 2 complete"
git tag -a wave3-start -m "Before Wave 3"
git tag -a wave3-done -m "Wave 3 complete"
```

---

## 12. 前端层处理 / Frontend Layer

### 12.1 Swift/macOS 前端瘦身策略

**Wave 1（保守）：**
- `macos/` 目录基本保持原样
- 硬锁 Apple Silicon（Xcode target: arm64-only）
- 删除明显的非目标平台残留（iOS/Catalyst/Intel 特判）

**Wave 2（纯化）：**
- 删除 Intel 特判 / x86_64 路径
- 保留 `@available` 检查（新系统增强路径，非跨平台噪音）

### 12.2 C API 管理

**策略：** Wave 1/2 设为"冻结面"，只允许删除确认为 GTK-only 的接口

**API 清单位置：** `docs/C_API_SURFACE.md`

**分类：**
- `Required` - Swift 调用中
- `Deprecated` - 准备删，保留 1-2 个 tag
- `Removed` - 已删，记录 RF-ID

---

## 13. 配置系统 / Configuration System

### 13.1 未知配置键处理

**策略：** 警告 + 忽略（不拒绝启动）

**行为：**
- 每个未知键只警告一次（避免刷屏）
- 警告信息包含：键名、行号、建议
- 示例：`Warning: Unknown config key 'gtk-titlebar' at line 42. This fork is macOS-only; linux/gtk keys are ignored.`

**严格模式（CI/自测用）：**
```bash
GHOSTTY_STRICT_CONFIG=1 ./Ghostty.app/Contents/MacOS/ghostty
# 未知键直接 error
```

### 13.2 配置代码处理

**策略：** `src/config/` 只做"去掉平台默认值/死引用"，不做大改

---

## 14. 文档策略 / Documentation Strategy

### 14.1 文档处理矩阵

| 文档 | 处理 | 说明 |
|------|------|------|
| `README.md` | 重写 | macOS-only 声明、upstream 基线、目标/非目标 |
| `CONTRIBUTING.md` | 极简化 | 欢迎但 best-effort |
| `HACKING.md` | 保留 | 学习参考，补 fork 差异段 |
| `po/` | 删除 | i18n 不需要 |
| `LICENSE` | 保留 | 继承 MIT |

### 14.2 新增文档

| 文档/文件 | 用途 |
|-----------|------|
| `UPSTREAM_BASE.md` | 上游基线唯一真相（tag + commit SHA + 日期 + 说明） |
| `TOOLCHAIN.lock.md` | 锁定并记录 Zig/Xcode/macOS/SDK 等复现要素 |
| `.zig-version` | Zig 版本唯一真相（CI/本地统一读取） |
| `docs/QUARANTINE_REGISTRY.md` | Quarantine 登记表（Owner/到期裁决/证据链） |
| `PRUNING_CONTRACT.md` | 本规格说明的执行版（更偏“操作手册”） |
| `docs/adr/` | 架构决策记录（替代“考古注释”） |
| `REMOVED_FEATURES.md` | 删除功能清单 + RF-ID（含证据与回滚点） |


### 14.3 代码注释策略

**原则：** 不做"考古注释"，历史放到 ADR/RF

**禁止：**
```zig
// NOTE: Removed Linux path, original implementation was:
// if (builtin.os.tag == .linux) { ... }
```

**正确做法：** 记录在 `docs/adr/ADR-xxx.md` 或 `REMOVED_FEATURES.md`

---

## 15. 错误处理 / Error Handling

### 15.1 平台检查错误信息

**格式：** 三段式（直给 + 指引 + 身份）

```
Error: This fork only supports aarch64-macos (Apple Silicon).
       See README.md: Supported Platforms section.
       Forked from upstream Ghostty at <commit/tag>.
```

### 15.2 运行时诊断

| 检测项 | 行为 |
|--------|------|
| Rosetta 2 运行 | 强烈警告（性能/bug 风险） |
| macOS 版本过低 | 退出并提示最低版本 |
| 关键能力缺失 | 仅对会导致崩溃/黑屏的缺失提示 |

**工程落点（建议固定，不允许漂移）：**
| 检测项 | 触发时机 | 实现入口（建议） | 文案/动作 |
|--------|----------|------------------|-----------|
| Rosetta 2 | App 启动 early init | `src/main.zig`（或 Swift 启动后立即调用 C API） | `Warning: Running under Rosetta 2...` |
| macOS 最低版本 | App 启动 early init | 同上 | `This fork requires macOS >= <MIN_MACOS>.` 并 exit(1) |
| Metal/关键渲染能力 | 创建渲染上下文时 | 渲染初始化模块 | 失败即给出明确原因并安全退出 |


---

## 16. 版本与发布 / Versioning & Release

### 16.1 版本号策略

**方案：** 独立 semver + 记录 upstream 基线

```
VERSION: 0.1.0
UPSTREAM_BASE: Based on Ghostty v1.x.x (commit abc123)
```

### 16.2 发布形式

| 形式 | 优先级 | 说明 |
|------|--------|------|
| 源码 | 主推 | GitHub Release |
| 预编译 .app | 主推 | Release 附带 .app.zip |
| Homebrew tap | 延后 | 稳定后再加 |

---

## 17. 上游策略 / Upstream Strategy

### 17.1 同步策略

| 维度 | 决策 |
|------|------|
| **频率** | 每季度浏览 CHANGELOG |
| **范围** | terminal/unicode bugfix + 安全修复 |
| **方式** | 按需 cherry-pick |

### 17.2 同步流程

```bash
# 1. 添加上游 remote
git remote add upstream https://github.com/ghostty-org/ghostty.git

# 2. 获取上游更新
git fetch upstream

# 3. 查看变更
git log upstream/main --oneline -- src/terminal/ src/unicode/

# 4. Cherry-pick 需要的 commit
git cherry-pick <commit-hash>

# 5. 解决冲突并测试
./scripts/verify.sh
```

---

## 18. 风险管理 / Risk Management

### 18.1 风险登记表

| 风险 | 影响 | 概率 | 缓解措施 |
|------|------|------|----------|
| 删错导致无法编译 | 高 | 中 | 每次删除前 commit，便于回滚 |
| 删除后运行时崩溃 | 高 | 低 | 验收三件套 + 手动测试 |
| 删除后某功能静默失效 | 中 | 中 | 功能 checklist 验收 |
| Quarantine 积累成技术债 | 低 | 中 | 5-tag 毕业规则 |
| 上游重大更新难合并 | 中 | 低 | 保持 terminal core 结构不变 |

### 18.2 回滚策略

```bash
# Level 1：单文件回滚
git checkout HEAD~1 -- <file>

# Level 2：整个 Wave 回滚
git reset --hard <wave-start-tag>

# Level 3：完全重来
git checkout main  # 回到 upstream fork 点
```

---

## 19. 附录 / Appendices

### 19.1 常用命令速查

**查找跨平台代码：**
```bash
# 查找所有 os 条件编译
rg "builtin\.os" src/

# 查找 Linux 专用代码
rg -l "linux|Linux" src/

# 查找 GTK 引用
rg -l "gtk|Gtk|GTK" src/

# 查找 OpenGL 引用
rg -l "opengl|OpenGL|gl\." src/
```

**验证删除安全性：**
```bash
# 检查文件是否被其他文件引用
rg "@import.*<filename>" src/

# 检查符号是否被使用
rg "<symbol_name>" src/
```

### 19.2 验收脚本模板

> 目标：把“验收”变成可执行接口。CI 与本地都只调用 `scripts/verify.sh`。

**scripts/verify_toolchain.sh（必须最先执行）：**
```bash
#!/bin/bash
set -euo pipefail

# 1) 平台与架构（本项目只支持 Apple Silicon）
test "$(uname -s)" = "Darwin"
test "$(uname -m)" = "arm64"

# 2) Zig 版本一致性（唯一真相：.zig-version）
ZIG_EXPECTED="$(cat .zig-version)"
ZIG_ACTUAL="$(zig version)"
test "$ZIG_ACTUAL" = "$ZIG_EXPECTED"

# 3) Xcode 信息（建议：与 TOOLCHAIN.lock.md 对齐；不一致至少输出告警）
xcodebuild -version
```

**scripts/verify.sh（唯一验收入口）：**
```bash
#!/bin/bash
set -euo pipefail

./scripts/verify_toolchain.sh

echo "=== Build (ReleaseFast) ==="
zig build -Doptimize=ReleaseFast

echo "=== Test ==="
zig build test

echo "=== Stress Output ==="
./scripts/stress_output.sh

echo "=== Manual Smoke ==="
echo "Open: zig-out/bin/Ghostty.app"
echo "Check: Chinese input / Retina clarity / scrolling / SSH"
```

**scripts/stress_output.sh（P0：必须有）：**
- **输入：** 无（或可选参数：行数）
- **通过标准：** 进程不崩溃、不卡死；输出完整；终端可继续交互

**scripts/verify_fonts.sh（P1：建议加入）：**
- **输入：** 固定样例文本（CJK/Emoji/Ligatures/VS16）
- **通过标准：** 目视/截图对比通过；至少覆盖 1 个 CJK 字体 + 1 个 Nerd Font

**scripts/bench_render.sh（P2：可选）：**
- **输入：** 固定输出脚本 + 计时
- **通过标准：** 记录指标，不做强制阈值（阈值由后续版本确立）


### 19.3 测试处理规则

| 测试类型 | 处理方式 |
|----------|----------|
| Linux/GTK 专属测试 | 删除 |
| 跨平台不支持的测试 | skip + RF-xxx 标记 |
| 核心功能测试 | 保留 |

**Skip 格式：**
```zig
test "linux feature" {
    return error.SkipZigTest; // RF-001: Linux-only
}
```

### 19.4 CI 配置模板

**.github/workflows/ci.yml:**
```yaml
name: CI

on: [push, pull_request]

jobs:
  build:
    runs-on: macos-14  # Apple Silicon runner
    steps:
      - uses: actions/checkout@v4

      - name: Read Zig version
        run: echo "ZIG_VERSION=$(cat .zig-version)" >> $GITHUB_ENV

      - name: Setup Zig
        uses: goto-bus-stop/setup-zig@v2
        with:
          version: ${{ env.ZIG_VERSION }}

      - name: Verify Toolchain
        run: ./scripts/verify_toolchain.sh

      - name: Build
        run: zig build -Doptimize=ReleaseFast

      - name: Test
        run: zig build test

      - name: Smoke/Acceptance
        run: ./scripts/verify.sh
```

---


---

## 变更日志 / Changelog

| 版本 | 日期 | 变更内容 |
|------|------|----------|
| 1.0.1 | 2026-01-10 | 固化基线/工具链锁定、完善 Hard Delete/Quarantine 规则、补齐验证脚本与 Wave 2 完成定义、更新 CI 模板 |
| 1.0.0 | 2026-01-10 | 初版规格说明，基于深度访谈完成 |

---

## 批准签署 / Approval

| 角色 | 签署 | 日期 |
|------|------|------|
| 项目负责人 | _________________ | __________ |

---

*本文档由产品经理访谈流程生成，作为 ghostty-m2 项目的权威规格说明。*

*This document was generated through a product manager interview process and serves as the authoritative specification for the ghostty-m2 project.*
