# Team Gamma 任务文档
## Frontend & Integration

**文档版本:** 1.0.0  
**最后更新:** 2026-01-11  
**基于规格:** GHOSTTY_M2_SPEC v1.0.1

---

## 1. 团队概述

### 1.1 团队使命

Team Gamma 负责 macOS 前端（Swift/AppKit）的维护和优化，包括 Xcode 项目配置、Intel 代码清理、运行时诊断实现，以及作为最终用户视角执行完整的验收测试。

### 1.2 核心职责

| 职责领域 | 具体内容 | 优先级 |
|----------|----------|--------|
| **Xcode 配置** | 项目设置、target 锁定 arm64 | P0 |
| **Swift 前端** | AppKit/SwiftUI 代码维护 | P1 |
| **Intel 清理** | 删除 x86_64 特定代码路径 | P1 |
| **运行时诊断** | Rosetta/macOS 版本检测 | P1 |
| **C API 消费** | 与 Beta 协作确保接口稳定 | P0 |
| **验收测试** | P0/P1/P2 完整验收执行 | P0 |

### 1.3 技能要求

| 技能 | 级别 | 用途 |
|------|------|------|
| Swift | 精通 | 前端代码维护 |
| AppKit/SwiftUI | 精通 | UI 层理解和修改 |
| Xcode | 精通 | 项目配置、构建设置 |
| C 语言 | 熟练 | C API 消费和桥接 |
| 终端体验 | 熟练 | 用户体验验收 |
| 测试方法论 | 熟练 | 验收测试设计和执行 |

### 1.4 负责目录

```
ghostty-m2/
├── macos/                 # 🔒 Gamma 独占
│   ├── Ghostty.xcodeproj/
│   │   └── project.pbxproj    # Xcode 项目配置
│   ├── Sources/
│   │   ├── App/               # 应用入口
│   │   ├── Features/          # 功能模块
│   │   ├── Helpers/           # 工具类
│   │   └── ...
│   ├── Resources/
│   └── Ghostty.entitlements
├── include/
│   └── ghostty.h          # 🔵 Beta 提供，Gamma 消费
└── docs/
    └── C_API_SURFACE.md   # 🔵 Gamma 创建，Beta 审核
```

---

## 2. 项目背景（共享上下文）

### 2.1 项目目标

将 Ghostty 瘦身为 **macOS arm64 专用版本**（Apple Silicon only）。

### 2.2 目标用户画像

| 特征 | 描述 |
|------|------|
| 硬件 | Apple Silicon Mac (M1/M2/M3/M4) |
| 系统 | macOS 14 Sonoma 或更高 |
| 用户类型 | 开发者、终端重度用户 |
| 使用场景 | 日常开发、SSH、本地 shell |

### 2.3 不支持的场景

| 场景 | 处理方式 |
|------|----------|
| Intel Mac | 启动时友好提示 |
| Rosetta 2 | 检测并警告 |
| macOS 13 及以下 | 系统要求检查 |
| 外部显示器非标 DPI | 最佳努力支持 |

### 2.4 验收优先级

| 级别 | 代号 | 含义 | 对应 Wave |
|------|------|------|----------|
| P0 | 能跑 | 应用启动、基本输入输出 | Wave 1 |
| P1 | 可用 | 分屏、Tab、稳定性 | Wave 2 |
| P2 | 好用 | 性能优化、边缘场景 | Wave 3 |

---

## 3. Wave 1 任务清单 (Days 1-5)

### 3.1 任务总览

**目标:** 确保应用能在 arm64 macOS 上正常启动和基本使用

**总估时:** ~15 小时（约 2 个工作日）

**前置依赖:** 
- Team Alpha: build.zig 硬锁定 (A1.5)
- Team Beta: GTK 删除完成 (B1.11)

### 3.2 详细任务

#### G1.1 Xcode 项目分析

| 属性 | 值 |
|------|-----|
| **ID** | G1.1 |
| **估时** | 2 小时 |
| **前置** | 无 |
| **交付物** | Xcode 项目分析报告 |
| **验收标准** | 架构清晰，修改点明确 |

**分析要点：**
- 当前支持的架构 (arm64, x86_64)
- Build Settings 中的架构相关配置
- Swift 代码中的架构判断
- 依赖的 C API 入口点

**执行步骤：**
1. 打开 `macos/Ghostty.xcodeproj`
2. 检查 Build Settings → Architectures
3. 搜索 `#if arch` 等架构相关代码
4. 记录需要修改的配置项

---

#### G1.2 Intel 代码量评估

| 属性 | 值 |
|------|-----|
| **ID** | G1.2 |
| **估时** | 1 小时 |
| **前置** | G1.1 |
| **交付物** | Intel 特定代码清单 |
| **验收标准** | 工作量明确 |

**搜索关键词：**
```bash
# 在 macos/Sources 中搜索
rg "x86_64|intel|Intel|#if arch" macos/Sources/
rg "ProcessInfo.*isTranslated" macos/Sources/
```

---

#### G1.3 C API 清单创建 ⭐ 关键任务

| 属性 | 值 |
|------|-----|
| **ID** | G1.3 |
| **估时** | 3 小时 |
| **前置** | 无 |
| **交付物** | `docs/C_API_SURFACE.md` |
| **验收标准** | 分类完整，签名准确 |

**文件模板：**
```markdown
# C API Surface

## 概述

本文档记录 Swift 前端消费的 C API 清单，用于确保 Beta 团队的修改不破坏接口。

## API 分类

### 核心生命周期

| 函数 | 签名 | 用途 | 状态 |
|------|------|------|------|
| ghostty_init | `int ghostty_init(void)` | 初始化 | 🔒 Frozen |
| ghostty_deinit | `void ghostty_deinit(void)` | 清理 | 🔒 Frozen |

### 终端操作

| 函数 | 签名 | 用途 | 状态 |
|------|------|------|------|
| ... | ... | ... | ... |

### 渲染相关

| 函数 | 签名 | 用途 | 状态 |
|------|------|------|------|
| ... | ... | ... | ... |

## 状态说明

- 🔒 **Frozen**: Wave 1-2 不可变
- 🔵 **Stable**: 可修改但需通知
- ⚠️ **Deprecated**: 计划移除
```

---

#### G1.4 Xcode target arm64 锁定

| 属性 | 值 |
|------|-----|
| **ID** | G1.4 |
| **估时** | 2 小时 |
| **前置** | A1.5 (Alpha build.zig 硬锁) |
| **交付物** | Xcode 配置修改 |
| **验收标准** | 无 x86_64 构建选项 |

**修改步骤：**
1. 打开 Xcode 项目
2. 选择 Target → Build Settings
3. 找到 `ARCHS` 设置
4. 修改为仅 `arm64`
5. 删除 `VALID_ARCHS` 中的 x86_64
6. 确认 `EXCLUDED_ARCHS` 包含 x86_64

**验证：**
```bash
# 尝试构建应只生成 arm64
xcodebuild -project macos/Ghostty.xcodeproj -scheme Ghostty -arch arm64 build
```

---

#### G1.5 P0 验收执行 ⭐ 关键任务

| 属性 | 值 |
|------|-----|
| **ID** | G1.5 |
| **估时** | 4 小时 |
| **前置** | B1.11 (Beta Gate 验证) |
| **交付物** | P0 验收报告 |
| **验收标准** | 所有 P0 项通过 |

**P0 验收清单：**

| 编号 | 测试项 | 预期结果 | 实际结果 | 状态 |
|------|--------|----------|----------|------|
| P0-01 | 应用启动 | 无崩溃，窗口显示 | | |
| P0-02 | Shell 初始化 | 默认 shell 正常启动 | | |
| P0-03 | 命令执行 | `ls`, `cd`, `echo` 正常 | | |
| P0-04 | 中文输入 | 输入法可用，显示正确 | | |
| P0-05 | 中文显示 | 中文字符渲染正确 | | |
| P0-06 | Retina 渲染 | 文字清晰，无模糊 | | |
| P0-07 | 滚动 | 鼠标/触控板滚动流畅 | | |
| P0-08 | 复制粘贴 | Cmd+C/V 正常工作 | | |
| P0-09 | 窗口调整 | 拖拽调整无卡顿 | | |
| P0-10 | SSH 连接 | ssh localhost 可连接 | | |

**执行步骤：**
```bash
# 1. 构建应用
zig build -Doptimize=ReleaseFast

# 2. 启动应用
open zig-out/Ghostty.app

# 3. 逐项执行测试
# 4. 记录结果
```

---

#### G1.6 中文输入验证

| 属性 | 值 |
|------|-----|
| **ID** | G1.6 |
| **估时** | 1 小时 |
| **前置** | G1.5 |
| **交付物** | 中文输入验证通过 |
| **验收标准** | 各输入法正常工作 |

**测试输入法：**
- [x] 系统拼音
- [x] 系统五笔（如有）
- [x] 搜狗输入法（如有）
- [x] 百度输入法（如有）

**测试内容：**
- 输入法切换
- 候选词选择
- 中英混合输入
- 特殊符号输入

---

#### G1.7 基础功能回归

| 属性 | 值 |
|------|-----|
| **ID** | G1.7 |
| **估时** | 2 小时 |
| **前置** | G1.5 |
| **交付物** | 回归测试通过 |
| **验收标准** | 功能正常 |

**回归清单：**
- [ ] 新建窗口 (Cmd+N)
- [ ] 关闭窗口 (Cmd+W)
- [ ] 字体大小调整 (Cmd++/-)
- [ ] 全屏切换
- [ ] 配置文件加载

---

### 3.3 Wave 1 时间线

```
Day 1: G1.1, G1.2 (分析工作)
Day 2: G1.3 (C API 清单)
Day 3: 等待 Alpha + Beta
Day 4: G1.4 (arm64 锁定), G1.5 ⭐ (P0 验收开始)
Day 5: G1.5 (继续), G1.6, G1.7, 配合集成
```

---

## 4. Wave 2 任务清单 (Days 6-15)

### 4.1 任务总览

**目标:** Intel 代码清理，运行时诊断，完整验收

**总估时:** ~29 小时（约 6 个工作日）

### 4.2 详细任务

#### G2.1 Intel 特判代码定位

| 属性 | 值 |
|------|-----|
| **ID** | G2.1 |
| **估时** | 2 小时 |
| **前置** | G1.1 |
| **交付物** | 代码位置清单 |
| **验收标准** | 所有 Intel 特判代码已定位 |

**搜索命令：**
```bash
# Swift 代码
rg "#if arch|x86_64|intel" macos/Sources/ --type swift

# 检查 ProcessInfo
rg "processInfo.*isTranslated" macos/Sources/
```

---

#### G2.2 Intel 特判删除

| 属性 | 值 |
|------|-----|
| **ID** | G2.2 |
| **估时** | 4 小时 |
| **前置** | G2.1 |
| **交付物** | 代码修改 |
| **验收标准** | 无 x86_64 代码路径 |

**修改原则：**
- `#if arch(x86_64)` 分支删除
- `#if arch(arm64)` 保留内容，删除条件判断
- Intel 特定优化代码删除

---

#### G2.3 Rosetta 2 检测实现 ⭐ 新功能

| 属性 | 值 |
|------|-----|
| **ID** | G2.3 |
| **估时** | 3 小时 |
| **前置** | 无 |
| **交付物** | Rosetta 检测功能代码 |
| **验收标准** | 检测准确，提示友好 |

**实现代码：**
```swift
import Foundation

extension ProcessInfo {
    /// 检测是否运行在 Rosetta 2 翻译环境下
    var isRunningUnderRosetta: Bool {
        var ret: Int32 = 0
        var size = MemoryLayout<Int32>.size
        let result = sysctlbyname(
            "sysctl.proc_translated",
            &ret,
            &size,
            nil,
            0
        )
        return result == 0 && ret == 1
    }
}

// 使用示例
func checkEnvironment() {
    if ProcessInfo.processInfo.isRunningUnderRosetta {
        showWarning(
            title: "不支持的运行环境",
            message: "Ghostty M2 需要在 Apple Silicon Mac 上原生运行。\n请下载 arm64 版本或在原生环境中运行。"
        )
    }
}
```

---

#### G2.4 macOS 版本检测实现

| 属性 | 值 |
|------|-----|
| **ID** | G2.4 |
| **估时** | 2 小时 |
| **前置** | 无 |
| **交付物** | macOS 版本检测代码 |
| **验收标准** | 检测有效 |

**实现代码：**
```swift
func checkMacOSVersion() {
    let version = ProcessInfo.processInfo.operatingSystemVersion

    // 要求 macOS 14 (Sonoma) 或更高
    if version.majorVersion < 14 {
        showWarning(
            title: "系统版本过低",
            message: "Ghostty M2 需要 macOS 14 Sonoma 或更高版本。\n当前版本: \(version.majorVersion).\(version.minorVersion)"
        )
    }
}
```

---

#### G2.5 运行时诊断集成

| 属性 | 值 |
|------|-----|
| **ID** | G2.5 |
| **估时** | 2 小时 |
| **前置** | G2.3, G2.4 |
| **交付物** | 启动时诊断集成 |
| **验收标准** | 启动时自动检测 |

**集成位置：** AppDelegate 或 App 入口

```swift
@main
struct GhosttyApp: App {
    init() {
        runEnvironmentDiagnostics()
    }

    private func runEnvironmentDiagnostics() {
        // 1. Rosetta 检测
        if ProcessInfo.processInfo.isRunningUnderRosetta {
            showRosettaWarning()
            return
        }

        // 2. macOS 版本检测
        checkMacOSVersion()

        // 3. 架构验证
        #if !arch(arm64)
        fatalError("Ghostty M2 requires arm64 architecture")
        #endif
    }
}
```

---

#### G2.6 分屏/Tab 回归测试

| 属性 | 值 |
|------|-----|
| **ID** | G2.6 |
| **估时** | 2 小时 |
| **前置** | B2.11 (Beta Wave 2 验证) |
| **交付物** | 测试报告 |
| **验收标准** | 功能正常 |

**测试清单：**
| 功能 | 快捷键 | 预期 | 实际 | 状态 |
|------|--------|------|------|------|
| 水平分屏 | Cmd+D | 窗口水平分割 | | |
| 垂直分屏 | Cmd+Shift+D | 窗口垂直分割 | | |
| 新建 Tab | Cmd+T | 新标签页 | | |
| 关闭 Tab | Cmd+W | 关闭当前 | | |
| 切换 Tab | Cmd+1-9 | 切换到对应标签 | | |
| 分屏切换 | Cmd+[ / ] | 切换分屏焦点 | | |

---

#### G2.7 外接显示器测试

| 属性 | 值 |
|------|-----|
| **ID** | G2.7 |
| **估时** | 1 小时 |
| **前置** | B2.11 |
| **交付物** | 测试报告 |
| **验收标准** | 渲染正确 |

**测试场景：**
- [ ] 内置显示器 (Retina)
- [ ] 外接 4K 显示器
- [ ] 外接非 Retina 显示器
- [ ] 窗口跨显示器拖拽
- [ ] 不同 DPI 切换

---

#### G2.8 8h 运行稳定性测试

| 属性 | 值 |
|------|-----|
| **ID** | G2.8 |
| **估时** | 8 小时（可后台）|
| **前置** | B2.11 |
| **交付物** | 稳定性测试报告 |
| **验收标准** | 内存 < 500MB，无崩溃 |

**测试脚本：**
```bash
#!/bin/bash
# 8小时稳定性测试

LOG_FILE="stability_test_$(date +%Y%m%d_%H%M%S).log"

echo "Starting 8-hour stability test..." | tee -a $LOG_FILE

for i in {1..480}; do  # 每分钟检查一次，共8小时
    TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

    # 获取内存使用
    MEM=$(ps -o rss= -p $(pgrep -x ghostty) 2>/dev/null | awk '{print $1/1024}')

    if [[ -z "$MEM" ]]; then
        echo "$TIMESTAMP: ❌ Process not found - possible crash!" | tee -a $LOG_FILE
        exit 1
    fi

    echo "$TIMESTAMP: Memory: ${MEM}MB" | tee -a $LOG_FILE

    # 检查内存是否超限
    if (( $(echo "$MEM > 500" | bc -l) )); then
        echo "$TIMESTAMP: ⚠️ Memory exceeded 500MB!" | tee -a $LOG_FILE
    fi

    sleep 60
done

echo "Stability test completed successfully!" | tee -a $LOG_FILE
```

---

#### G2.9 P1 完整验收

| 属性 | 值 |
|------|-----|
| **ID** | G2.9 |
| **估时** | 3 小时 |
| **前置** | G2.6, G2.7, G2.8 |
| **交付物** | P1 验收报告 |
| **验收标准** | 所有 P1 项通过 |

**P1 验收清单：**

| 编号 | 测试项 | 预期结果 | 状态 |
|------|--------|----------|------|
| P1-01 | P0 全部项 | 仍然通过 | |
| P1-02 | 分屏功能 | 正常 | |
| P1-03 | Tab 功能 | 正常 | |
| P1-04 | 外接显示器 | 渲染正确 | |
| P1-05 | 8h 稳定性 | 内存 < 500MB | |
| P1-06 | 无跨平台残留 | 代码检查通过 | |

---

#### G2.10 用户体验回归

| 属性 | 值 |
|------|-----|
| **ID** | G2.10 |
| **估时** | 2 小时 |
| **前置** | G2.9 |
| **交付物** | 体验回归报告 |
| **验收标准** | 体验与上游一致 |

---

### 4.3 Wave 2 时间线

```
Day 6-7: G2.1, G2.2 (Intel 清理)
Day 8-9: G2.3, G2.4, G2.5 (运行时诊断)
Day 10-11: 等待 Beta Wave 2 完成
Day 12: G2.6, G2.7 (回归测试)
Day 13-14: G2.8 (稳定性测试，可后台)
Day 15: G2.9, G2.10 (完整验收)
```

---

## 5. 与其他团队的接口

### 5.1 Gamma ← Alpha 接口

**等待交付：**
- A1.5: build.zig 硬锁定
- A1.7: verify.sh 验收脚本

### 5.2 Gamma ← Beta 接口

**等待交付：**
- B1.11: Wave 1 Gate 验证（触发 P0 验收）
- B2.11: Wave 2 Gate 验证（触发 P1 验收）

**接口约定：**

| 接口点 | 约定 | Gamma 关注点 |
|--------|------|--------------|
| C API 签名 | Wave 1-2 冻结 | 现有调用不变 |
| 枚举/常量 | 新增允许 | 检查新增是否需要适配 |

### 5.3 Gamma → Alpha 接口

**提供内容：**
- Xcode 构建命令
- 验收脚本补充需求

---

## 6. 风险与应急预案

### 6.1 风险清单

| ID | 风险 | 影响 | 概率 | 缓解措施 |
|----|------|------|------|----------|
| R-G1 | C API 变更破坏前端 | 高 | 低 | 冻结 + 快速沟通 |
| R-G2 | 验收发现严重 bug | 高 | 中 | 及时反馈，阻塞集成 |
| R-G3 | Xcode 版本兼容 | 中 | 低 | 统一 Xcode 版本 |

### 6.2 Bug 反馈模板

```markdown
## Bug 报告

**发现阶段:** P0/P1/P2 验收
**测试项:** P0-XX
**严重程度:** 🔴 Critical / 🟡 Major / 🟢 Minor

### 复现步骤
1. ...
2. ...

### 预期行为
...

### 实际行为
...

### 环境信息
- macOS:
- Xcode:
- Commit:

### 截图/日志
...
```

---

## 7. 关键命令速查

```bash
# Zig 构建
zig build -Doptimize=ReleaseFast

# 运行验收脚本
./scripts/verify.sh

# 搜索 Intel 代码
rg "x86_64|intel" macos/Sources/ --type swift

# 检查 Rosetta
sysctl -n sysctl.proc_translated

# 检查进程内存
ps -o rss= -p $(pgrep -x ghostty) | awk '{print $1/1024 " MB"}'

# Xcode 构建
xcodebuild -project macos/Ghostty.xcodeproj -scheme Ghostty build
```

---

## 8. 检查清单

### Wave 1 完成检查清单

- [ ] Xcode 项目分析完成
- [ ] Intel 代码量评估完成
- [ ] C API 清单创建完成
- [ ] Xcode arm64 锁定完成
- [ ] P0 验收全部通过
- [ ] 中文输入验证通过
- [ ] 基础功能回归通过

### Wave 2 完成检查清单

- [ ] Intel 特判代码已删除
- [ ] Rosetta 检测已实现
- [ ] macOS 版本检测已实现
- [ ] 运行时诊断已集成
- [ ] 分屏/Tab 功能正常
- [ ] 外接显示器测试通过
- [ ] 8h 稳定性测试通过
- [ ] P1 验收全部通过

---

*Team Gamma - 用户体验的守护者*

