# Ghostty M2 并行开发仓库执行规范（可直接落地）
**版本:** 1.0.0  
**日期:** 2026-01-11  
**适用范围:** Ghostty M2（macOS Apple Silicon only）重构项目的三团队并行开发（按 Wave 并行）fileciteturn3file0turn3file14turn3file11

> 目标：把“并行开发架构与任务分解”中的约束，**固化为仓库级可执行规则**（分支、CODEOWNERS、PR 模板、标签、集成节拍、冻结面治理）。fileciteturn3file0turn3file12turn3file9

---

## 0. 术语与原则

- **Wave 并行**：Wave 1/2/3 每个 Wave 内，Alpha/Beta/Gamma 同时推进，各自只在自己的 Wave 分支上合入，最终在**固定集成窗口**由 Alpha 牵头按顺序合到 `main`。fileciteturn3file12turn3file14
- **CI Always Green**：任何进入受保护分支的合并必须先通过 `./scripts/verify.sh`。fileciteturn3file9turn3file14
- **冻结面（Frozen Surface）**：
  - `build.zig`（构建/目标锁定面）Alpha 主责，Beta 变更必须走“提需求+协商”。fileciteturn3file0turn3file13
  - `include/ghostty.h`（C API 面）Beta 提供、Gamma 消费，Wave 1/2 默认冻结，变更必须双 Lead Review。fileciteturn3file0turn3file14
- **Never Touch Zone**：`src/terminal/`、`src/termio/`、`src/unicode/` 禁止语义修改（必要修复必须升级为“全员评审”）。fileciteturn3file9turn3file5

---

## 1. 分支模型（按 Wave 并行）

### 1.1 分支命名

- 受保护主干：`main`
- Wave 分支（每个 Wave 三条）：
  - `wave1/alpha`、`wave1/beta`、`wave1/gamma`
  - `wave2/alpha`、`wave2/beta`、`wave2/gamma`
  - `wave3/alpha`、`wave3/beta`、`wave3/gamma`（可选）

> 说明：该命名与任务文档的分支策略一致。fileciteturn3file12

### 1.2 PR 流程（强制）

1. 开发者从对应 Wave 分支切出短分支：
   - `feature/<team>/<short>` 或 `fix/<team>/<short>`
2. PR **只能**提到对应 Wave 分支：
   - Alpha 相关 → `waveX/alpha`
   - Beta 相关 → `waveX/beta`
   - Gamma 相关 → `waveX/gamma`
3. Wave 分支由该团队 Lead 合并（遵守 CODEOWNERS + CI）
4. **集成窗口**：由 Alpha Lead 按顺序将 `waveX/alpha → waveX/beta → waveX/gamma` 合到 `main`，每一步都跑 Gate：`./scripts/verify.sh`。fileciteturn3file14turn3file6

> 禁止：个人直接向 `main` 提 PR（除非 Alpha Lead 标记为 `hotfix` 且明确说明原因）。

---

## 2. 集成节拍（固定窗口）

**建议窗口（America/Los_Angeles）：**
- 上午：10:30（集成 + 打标签前置检查）
- 下午：17:30（当日收口集成）

规则：
- 只有集成窗口允许向 `main` 合并（hotfix 例外）。
- 每次合并 `waveX/* -> main` 必须：
  1) CI 全绿  
  2) 本地或 CI Gate 通过：`./scripts/verify.sh`  
  3) 变更记录更新（如涉及冻结面/删除/Quarantine）fileciteturn3file14turn3file2

---

## 3. CODEOWNERS（目录所有权）与强制评审

仓库已提供 `.github/CODEOWNERS`（见本包）。它把“目录级隔离/冲突热点治理”变成强约束：fileciteturn3file12turn3file13

- Alpha owns: `build.zig`、`.github/`、`scripts/`、工具链锁文件与总文档
- Beta owns: `src/renderer/`、`src/font/`、`pkg/`、`src/apprt/`（非 Swift 前端部分）
- Gamma owns: `macos/`、Xcode 与 SwiftUI 集成
- `include/ghostty.h`：Beta + Gamma 双 CodeOwner（强制双审）fileciteturn3file0turn3file14

> 你需要把 CODEOWNERS 里的占位符团队名替换为实际 GitHub Teams/用户。

---

## 4. PR 规范（标题、标签、模板强制）

### 4.1 PR 标题格式（强制）

`[<Team>][W<Wave>] <一句话描述>`

示例（与任务文档一致）：fileciteturn3file1
- `[Alpha][W1] Lock build target to aarch64-macos`
- `[Beta][W1] Remove GTK frontend`
- `[Gamma][W2] Implement Rosetta detection`

### 4.2 标签（强制）

每个 PR 至少带：
- `team/alpha|team/beta|team/gamma`
- `wave/1|wave/2|wave/3`
- `type/*`（delete/build/ci/frontend/interface/docs/quarantine）

标签定义见 `.github/labels-parallel.yml` 与 `scripts/setup_github_labels.sh`。

---

## 5. 冻结面变更协议（强制）

### 5.1 `build.zig`（Alpha ↔ Beta）

- 任何会改变 build graph / step 名称 / target 解析的变更：
  - 必须提前在 PR 描述里写“对 Beta 的影响”
  - 必须 @Beta Lead review
  - 必须在合并后在同一 PR 或紧随 PR 更新 `docs/` 的依赖清单（如存在）fileciteturn3file0turn3file14

### 5.2 `include/ghostty.h`（Beta ↔ Gamma）

- Wave 1/2 默认冻结，只允许：
  - 新增（向后兼容）
  - 标记 Deprecated（删除必须提前 1 个 tag 预告）
- 任何变更必须：
  - Beta Lead + Gamma Lead 双 Review
  - 更新 `docs/C_API_SURFACE.md` 记录变更fileciteturn3file0turn3file11

---

## 6. 删除与回滚（.graveyard Gate-first）

删除相关 PR 必须遵循：先迁入 `.graveyard`、跑 Gate、再真删，避免误删导致长时间阻塞。fileciteturn3file2turn3file11

最低要求：
1. `git mv <path> .graveyard/<wave>/<team>/...`
2. Gate：`./scripts/verify.sh`
3. Gate 通过后 `git rm -r .graveyard/<wave>/<team>/...`（或在下一 PR 真删）
4. PR 打 `type/delete` + `risk/high`

---

## 7. 标签与里程碑（Tags）

每个 Wave 至少维护：`waveX-start`、`waveX-done`，用于回滚与 Quarantine 毕业判断。fileciteturn3file11turn3file2

建议约定：
- `wave1-start`：Wave 1 开工前（Fork/基线后）
- `wave1-done`：P0 全绿（I1）
- `wave2-start` / `wave2-done`：P1 全绿（I3）
- `wave3-*`：可选

---

## 8. GitHub Branch Protection（必须启用）

在 GitHub 仓库设置里对以下分支启用保护：
- `main`
- `wave*/alpha`
- `wave*/beta`
- `wave*/gamma`

最低建议项：
- Require pull request reviews before merging
- Require review from Code Owners
- Require status checks to pass before merging（至少包含 CI + verify 入口）
- Require linear history（可选，但强烈建议）
- Block force pushes（强烈建议）

---

## 9. 本包文件清单（直接复制进仓库）

- `CONTRIBUTING_PARALLEL.md`（本文件）
- `.github/CODEOWNERS`
- `.github/pull_request_template.md`
- `.github/labels-parallel.yml`
- `scripts/setup_github_labels.sh`

应用步骤见本包 `README_APPLY_THESE_FILES.md`。
