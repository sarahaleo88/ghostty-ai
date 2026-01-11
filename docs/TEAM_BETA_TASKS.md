# Team Beta 任务文档
## Core Zig Pruning

**文档版本:** 1.0.0  
**最后更新:** 2026-01-11  
**基于规格:** GHOSTTY_M2_SPEC v1.0.1

---

## 1. 团队概述

### 1.1 团队使命

Team Beta 负责 Zig 核心代码的瘦身工作，包括删除 GTK/Linux/Windows 前端、OpenGL 渲染器、以及评估/处理 FreeType 等跨平台依赖。Beta 是代码量削减的主力团队。

### 1.2 核心职责

| 职责领域 | 具体内容 | 优先级 |
|----------|----------|--------|
| **前端瘦身** | 删除 GTK、embedded 等非 macOS 前端 | P0 |
| **渲染器瘦身** | 删除 OpenGL，保留 Metal only | P1 |
| **字体层瘦身** | 评估 FreeType，保留 CoreText | P1 |
| **依赖清理** | 清理 pkg/ 下不需要的依赖 | P1 |
| **跨平台代码** | 删除 linux/windows 条件编译分支 | P1 |
| **C API 维护** | 与 Gamma 协作维护接口稳定性 | P0 |

### 1.3 技能要求

| 技能 | 级别 | 用途 |
|------|------|------|
| Zig 语言 | 精通 | 核心代码理解和修改 |
| 代码依赖分析 | 精通 | 识别删除影响范围 |
| 渲染架构 | 熟练 | Metal/OpenGL 理解 |
| 字体渲染 | 熟练 | CoreText/FreeType 理解 |
| C ABI | 熟练 | C API 接口维护 |

### 1.4 负责目录

```
ghostty-m2/
├── src/
│   ├── renderer/          # 🔒 Beta 独占 - 瘦身为 Metal only
│   │   ├── Metal.zig      # ✅ 保留
│   │   ├── OpenGL.zig     # ❌ 删除
│   │   └── opengl/        # ❌ 删除整个目录
│   ├── font/              # 🔒 Beta 独占 - 瘦身为 CoreText only
│   │   ├── main.zig
│   │   ├── coretext.zig   # ✅ 保留
│   │   └── freetype.zig   # ❓ 待裁决 (Quarantine/Delete)
│   ├── apprt/             # 🔒 Beta 主导，Gamma 可参与 macOS 部分
│   │   ├── apprt.zig
│   │   ├── gtk/           # ❌ 删除整个目录
│   │   ├── embedded/      # ❌ 删除整个目录
│   │   └── ...
│   └── config/            # 🔵 Beta 清理跨平台配置
├── pkg/                   # 🔒 Beta 独占 - 依赖管理
│   ├── freetype/          # ❓ 待裁决
│   ├── fontconfig/        # ❌ 删除 (Linux only)
│   ├── gtk4-layer-shell/  # ❌ 删除
│   └── ...
├── nix/                   # ❌ 删除整个目录
├── flatpak/               # ❌ 删除整个目录
├── snap/                  # ❌ 删除整个目录
├── po/                    # ❌ 删除整个目录
└── include/
    └── ghostty.h          # 🔵 Beta 提供，Gamma 消费
```

---

## 2. 项目背景（共享上下文）

### 2.1 删除决策框架

```
                    ┌─────────────────┐
                    │   代码片段 X    │
                    └────────┬────────┘
                             │
                    ┌────────▼────────┐
                    │ macOS arm64     │
                    │ 专属？          │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │ 是           │              │ 否
              ▼              │              ▼
        ┌─────────┐          │        ┌─────────────┐
        │  保留   │          │        │ 其他平台    │
        └─────────┘          │        │ 使用？      │
                             │        └──────┬──────┘
                             │               │
                             │    ┌──────────┼──────────┐
                             │    │ 是       │          │ 否
                             │    ▼          │          ▼
                             │ ┌────────┐    │    ┌──────────┐
                             │ │ 删除   │    │    │ 共享核心 │
                             │ └────────┘    │    │ 代码？   │
                             │               │    └────┬─────┘
                             │               │         │
                             │               │  ┌──────┼──────┐
                             │               │  │ 是   │      │ 否
                             │               │  ▼      │      ▼
                             │               │ 保留    │    删除
```

### 2.2 关键约束

| 约束 | 说明 |
|------|------|
| C API 冻结 | Wave 1-2 期间不修改 `include/ghostty.h` 签名 |
| Gate 验证 | 任何删除前必须通过 `verify.sh` |
| .graveyard | 删除先移入 `.graveyard`，验证后再真删 |
| Never-Touch | 不得修改 terminal/termio/unicode/input 核心 |

### 2.3 删除分类

| 分类 | 代号 | 行动 | 示例 |
|------|------|------|------|
| 硬删除 | HD | 立即删除 | GTK, OpenGL, Nix |
| 软删除 | SD | 条件编译移除 | 跨平台 if 分支 |
| 隔离观察 | Q | 移入 Quarantine | FreeType, SIMD |

---

## 3. Wave 1 任务清单 (Days 1-5)

### 3.1 任务总览

**目标:** 删除 GTK/Linux 前端和相关打包配置

**总估时:** ~18.5 小时（约 3 个工作日）

**前置依赖:** Team Alpha 完成 build.zig 硬锁定 (A1.5)

### 3.2 详细任务

#### B1.1 GTK 引用分析

| 属性 | 值 |
|------|-----|
| **ID** | B1.1 |
| **估时** | 2 小时 |
| **前置** | 无 |
| **交付物** | GTK 依赖分析报告 |
| **验收标准** | 依赖图清晰，删除范围明确 |

**执行步骤：**
```bash
# 1. 查找 GTK 相关文件
find src -name "*gtk*" -o -name "*Gtk*"

# 2. 分析 GTK 引用
rg "gtk" src/ --type zig -l

# 3. 分析 build.zig 中的 GTK 引用
rg "gtk" build.zig

# 4. 生成依赖图
rg "@import.*gtk" src/ --type zig
```

**预期发现：**
- `src/apprt/gtk/` - GTK 前端目录（整体删除）
- `build.zig` - GTK 构建入口（需清理）
- 其他零散引用

---

#### B1.2 GTK 前端删除 ⭐ 关键任务

| 属性 | 值 |
|------|-----|
| **ID** | B1.2 |
| **估时** | 4 小时 |
| **前置** | A1.5 (Alpha build.zig 硬锁), B1.1 |
| **交付物** | GTK 代码移入 `.graveyard` |
| **验收标准** | 无编译引用，构建通过 |

**执行步骤：**
```bash
# 1. 创建 graveyard 目录
mkdir -p .graveyard/wave1

# 2. 移动 GTK 前端
mv src/apprt/gtk .graveyard/wave1/

# 3. 更新 src/apprt/apprt.zig 移除 GTK 引用
# 编辑文件，注释或删除 GTK 相关 import 和代码路径

# 4. 验证编译
zig build -Doptimize=ReleaseFast
```

**代码修改示例 (src/apprt/apprt.zig)：**
```zig
// 删除或注释以下内容
// pub const gtk = @import("gtk/main.zig");

// 修改 Backend 枚举
pub const Backend = enum {
    // gtk,        // 删除
    macos,
    // ...
};
```

---

#### B1.3 build.zig GTK 入口删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.3 |
| **估时** | 2 小时 |
| **前置** | B1.2 |
| **交付物** | 修改后的 `build.zig` |
| **验收标准** | 编译通过，无 GTK 构建路径 |

**修改要点：**
- 删除 GTK Step 定义
- 删除 GTK 依赖配置
- 删除 GTK 相关的条件编译

---

#### B1.4 embedded 前端删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.4 |
| **估时** | 2 小时 |
| **前置** | B1.3 |
| **交付物** | embedded 代码移入 `.graveyard` |
| **验收标准** | 无编译引用 |

```bash
mv src/apprt/embedded .graveyard/wave1/
```

---

#### B1.5 Nix 目录删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.5 |
| **估时** | 1 小时 |
| **前置** | 无 |
| **交付物** | nix 目录移入 `.graveyard` |
| **验收标准** | 无依赖 |

```bash
mv nix .graveyard/wave1/
# 同时删除 flake.nix, flake.lock 等
mv flake.nix flake.lock .graveyard/wave1/
```

---

#### B1.6 Flatpak 目录删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.6 |
| **估时** | 0.5 小时 |
| **前置** | 无 |
| **交付物** | flatpak 目录移入 `.graveyard` |
| **验收标准** | 无依赖 |

```bash
mv flatpak .graveyard/wave1/
```

---

#### B1.7 Snap 目录删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.7 |
| **估时** | 0.5 小时 |
| **前置** | 无 |
| **交付物** | snap 目录移入 `.graveyard` |
| **验收标准** | 无依赖 |

```bash
mv snap .graveyard/wave1/
```

---

#### B1.8 po/ 目录删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.8 |
| **估时** | 0.5 小时 |
| **前置** | 无 |
| **交付物** | po 目录移入 `.graveyard` |
| **验收标准** | 无依赖 |

```bash
mv po .graveyard/wave1/
```

---

#### B1.9 pkg/fontconfig 分析

| 属性 | 值 |
|------|-----|
| **ID** | B1.9 |
| **估时** | 1 小时 |
| **前置** | 无 |
| **交付物** | 分析结果（可删/需保留） |
| **验收标准** | 结论明确 |

```bash
# 检查 fontconfig 使用情况
rg "fontconfig" src/ --type zig
rg "fontconfig" build.zig
```

**预期结论:** fontconfig 仅 Linux 使用，可删除

---

#### B1.10 pkg/gtk4-layer-shell 删除

| 属性 | 值 |
|------|-----|
| **ID** | B1.10 |
| **估时** | 1 小时 |
| **前置** | B1.2 |
| **交付物** | 删除完成 |
| **验收标准** | 无引用 |

```bash
mv pkg/gtk4-layer-shell .graveyard/wave1/
```

---

#### B1.11 Gate 验证执行 ⭐ 关键任务

| 属性 | 值 |
|------|-----|
| **ID** | B1.11 |
| **估时** | 2 小时 |
| **前置** | B1.2-B1.10 |
| **交付物** | 验证报告 |
| **验收标准** | verify.sh 全绿 |

**执行步骤：**
```bash
# 1. 运行完整验证
./scripts/verify.sh

# 2. 检查残留引用
rg "gtk|flatpak|snap|nix" src/ --type zig

# 3. 确认编译产物
file zig-out/bin/ghostty  # 应显示 arm64
```

**⚠️ 此任务完成后通知 Team Gamma**

---

#### B1.12 Hard Delete 确认

| 属性 | 值 |
|------|-----|
| **ID** | B1.12 |
| **估时** | 1 小时 |
| **前置** | B1.11 |
| **交付物** | .graveyard 清空，代码真删 |
| **验收标准** | 无 .graveyard 残留 |

```bash
# 验证通过后，真正删除
rm -rf .graveyard/wave1
git add -A
git commit -m "[Beta][W1] Hard delete GTK/Nix/Flatpak/Snap/po"
```

---

#### B1.13 RF 记录更新

| 属性 | 值 |
|------|-----|
| **ID** | B1.13 |
| **估时** | 1 小时 |
| **前置** | B1.12 |
| **交付物** | REMOVED_FEATURES.md 更新 |
| **验收标准** | 记录完整 |

**更新内容：**
```markdown
## Wave 1 删除记录

| 模块 | 原路径 | 删除原因 | 删除日期 |
|------|--------|----------|----------|
| GTK 前端 | src/apprt/gtk/ | Linux only | YYYY-MM-DD |
| embedded 前端 | src/apprt/embedded/ | 非 macOS | YYYY-MM-DD |
| Nix 配置 | nix/, flake.* | Linux only | YYYY-MM-DD |
| Flatpak | flatpak/ | Linux only | YYYY-MM-DD |
| Snap | snap/ | Linux only | YYYY-MM-DD |
| 翻译文件 | po/ | GTK only | YYYY-MM-DD |
```

---

### 3.3 Wave 1 时间线

```
Day 1: B1.1 (分析), 等待 Alpha
Day 2: B1.2 ⭐ (GTK删除), B1.3 (build.zig)
Day 3: B1.4-B1.8 (其他目录删除), B1.9-B1.10
Day 4: B1.11 ⭐ (Gate验证), B1.12 (Hard Delete)
Day 5: B1.13 (记录更新), 配合集成
```

---

## 4. Wave 2 任务清单 (Days 6-15)

### 4.1 任务总览

**目标:** 删除 OpenGL，处理 FreeType，清理跨平台代码

**总估时:** ~35 小时（约 7 个工作日）

### 4.2 详细任务

#### B2.1 OpenGL 引用分析

| 属性 | 值 |
|------|-----|
| **ID** | B2.1 |
| **估时** | 2 小时 |
| **前置** | Wave 1 完成 |
| **交付物** | OpenGL 依赖分析报告 |
| **验收标准** | 依赖图清晰 |

```bash
# 查找 OpenGL 相关文件
find src -name "*opengl*" -o -name "*OpenGL*"
rg "opengl|OpenGL" src/ --type zig -l
```

---

#### B2.2 OpenGL.zig 删除

| 属性 | 值 |
|------|-----|
| **ID** | B2.2 |
| **估时** | 3 小时 |
| **前置** | B2.1 |
| **交付物** | OpenGL.zig 移入 .graveyard |
| **验收标准** | 无编译引用 |

---

#### B2.3 opengl/ 目录删除

| 属性 | 值 |
|------|-----|
| **ID** | B2.3 |
| **估时** | 2 小时 |
| **前置** | B2.2 |
| **交付物** | opengl 目录删除 |
| **验收标准** | 无残留 |

---

#### B2.4 renderer 入口纯化

| 属性 | 值 |
|------|-----|
| **ID** | B2.4 |
| **估时** | 2 小时 |
| **前置** | B2.3 |
| **交付物** | renderer 仅保留 Metal |
| **验收标准** | Metal only 验证通过 |

---

#### B2.5 FreeType 引用分析

| 属性 | 值 |
|------|-----|
| **ID** | B2.5 |
| **估时** | 2 小时 |
| **前置** | 无 |
| **交付物** | FreeType 依赖分析报告 |
| **验收标准** | 裁决依据充分 |

**分析要点：**
- 是否有 macOS 代码路径使用 FreeType？
- CoreText 是否完全覆盖字体需求？
- 删除 FreeType 的风险评估

---

#### B2.6 FreeType 门槛验证

| 属性 | 值 |
|------|-----|
| **ID** | B2.6 |
| **估时** | 4 小时 |
| **前置** | B2.5 |
| **交付物** | 验证结果（通过/失败） |
| **验收标准** | CJK 字体、Emoji、连字测试通过 |

**验证清单：**
- [ ] 中文字体渲染正确
- [ ] 日文字体渲染正确
- [ ] Emoji 渲染正确
- [ ] 编程连字 (ligatures) 正常
- [ ] 不同字重切换正常

---

#### B2.7 FreeType 裁决执行

| 属性 | 值 |
|------|-----|
| **ID** | B2.7 |
| **估时** | 3 小时 |
| **前置** | B2.6 |
| **交付物** | Delete 或 Quarantine |
| **验收标准** | 状态明确，记录完整 |

**裁决路径：**
- **验证通过** → Delete FreeType
- **验证失败** → Quarantine，登记 Registry

---

#### B2.8-B2.12 其他 Wave 2 任务

| ID | 任务 | 估时 | 前置 | 交付物 |
|----|------|------|------|--------|
| B2.8 | 跨平台条件分析 | 3h | - | 清单 |
| B2.9 | 跨平台条件清理 | 8h | B2.8 | 代码修改 |
| B2.10 | pkg/freetype 处理 | 2h | B2.7 | 删除/隔离 |
| B2.11 | Gate 验证执行 | 2h | 全部 | verify.sh 绿 |
| B2.12 | RF 记录更新 | 2h | B2.11 | 文档完整 |

---

## 5. 与其他团队的接口

### 5.1 Beta ← Alpha 接口

**等待交付：**
- A1.5: build.zig 硬锁定（Beta 工作前置）
- A1.7: verify.sh（Beta 验证工具）

**接收方式：** Alpha 在 Slack 通知

### 5.2 Beta → Gamma 接口

**接口文件:** `include/ghostty.h`

| 接口点 | 约定 | 变更协议 |
|--------|------|----------|
| C API 签名 | Wave 1-2 冻结 | 不可变 |
| 枚举/常量 | 新增允许，删除需协商 | 双方 Review |
| 回调函数 | 签名不可变 | 不可变 |

**通知时机：** B1.11 完成后通知 Gamma 开始验收

### 5.3 通知模板

**B1.11 完成通知（发给 Gamma）：**
```
@Team-Gamma

Wave 1 代码删除完成 ✅

删除内容：
- GTK 前端
- Nix/Flatpak/Snap 打包
- po/ 翻译

Gate 验证：已通过
C API：未变更

你们现在可以开始 P0 验收了。

Commit: <hash>
```

---

## 6. 风险与应急预案

### 6.1 风险清单

| ID | 风险 | 影响 | 概率 | 缓解措施 |
|----|------|------|------|----------|
| R-B1 | 删除导致隐性依赖暴露 | 高 | 中 | .graveyard + Gate |
| R-B2 | FreeType 删除影响字体 | 高 | 低 | 充分验证再裁决 |
| R-B3 | C API 意外变更 | 高 | 低 | 冻结 + Review |

### 6.2 回滚策略

```bash
# 从 .graveyard 恢复
mv .graveyard/wave1/gtk src/apprt/

# 回滚到 wave-start
git reset --hard wave1-done
```

---

## 7. 关键命令速查

```bash
# 查找引用
rg "gtk|opengl|freetype" src/ --type zig

# 查找文件
find src -name "*gtk*"

# 移入 graveyard
mv <path> .graveyard/wave1/

# 验证编译
zig build -Doptimize=ReleaseFast

# 运行验收
./scripts/verify.sh

# 检查架构
file zig-out/bin/ghostty
```

---

## 8. 检查清单

### Wave 1 完成检查清单

- [ ] GTK 前端已删除
- [ ] embedded 前端已删除
- [ ] Nix 配置已删除
- [ ] Flatpak 配置已删除
- [ ] Snap 配置已删除
- [ ] po/ 已删除
- [ ] build.zig 已清理 GTK 入口
- [ ] verify.sh 全绿
- [ ] .graveyard 已清空
- [ ] REMOVED_FEATURES.md 已更新
- [ ] Gamma 团队已通知

### Wave 2 完成检查清单

- [ ] OpenGL 已删除
- [ ] FreeType 已裁决
- [ ] 跨平台条件已清理
- [ ] renderer 仅 Metal
- [ ] font 仅 CoreText（或 Quarantine）
- [ ] verify.sh 全绿

---

*Team Beta - 代码瘦身的主力军*

