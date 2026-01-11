## PR 标题（必须）
格式：`[<Team>][W<Wave>] <一句话描述>`
示例：`[Beta][W1] Remove GTK frontend`

---

## 变更摘要
- 

## 影响范围
- 影响目录：
- 影响团队：
- 是否触碰冻结面（勾选）：
  - [ ] build.zig
  - [ ] include/ghostty.h
  - [ ] Never Touch Zone（src/terminal|termio|unicode）

## Gate / 测试（必须）
- [ ] 已运行：`./scripts/verify.sh`（或 CI 等价输出）
- [ ] 若为删除类变更：已遵循 `.graveyard → verify → delete` 流程
- [ ] 若涉及 C API：已更新 `docs/C_API_SURFACE.md` 且 Beta+Gamma 双 Lead Review
- [ ] 若涉及 build.zig：已 @Beta Lead Review 且说明对其影响

## 关联任务
- Task: A1.x / B1.x / G1.x
- Milestone: I1 / I2 / I3

## 风险与回滚
- 风险等级：low / medium / high
- 回滚方式：git revert / 回到 wave-start tag / 从 .graveyard 恢复

## 交接说明（可选但推荐）
- 给下游团队的注意事项：
