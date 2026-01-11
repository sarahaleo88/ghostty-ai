# 如何把这些文件落地到仓库（5分钟内）

> 目标：把并行协作规则从“文档”变成“仓库强约束”。

## 1) 把文件复制到你的仓库根目录（保持路径不变）

本包包含：
- `CONTRIBUTING_PARALLEL.md`
- `.github/CODEOWNERS`
- `.github/pull_request_template.md`
- `.github/labels-parallel.yml`
- `scripts/setup_github_labels.sh`

## 2) 提交到仓库

```bash
git add CONTRIBUTING_PARALLEL.md .github/CODEOWNERS .github/pull_request_template.md .github/labels-parallel.yml scripts/setup_github_labels.sh
git commit -m "chore: add parallel development governance files"
git push
```

## 3) 在 GitHub 上启用分支保护（必须）

Repo → Settings → Branches → Add rule：

- 规则 1：`main`
- 规则 2：`wave*/alpha`
- 规则 3：`wave*/beta`
- 规则 4：`wave*/gamma`

勾选：
- Require a pull request before merging
- Require approvals (建议 1 或 2)
- Require review from Code Owners
- Require status checks to pass (选择 CI 工作流)
- Block force pushes

## 4) 创建 GitHub Teams（或替换 CODEOWNERS 为具体用户）

把 `.github/CODEOWNERS` 里的：
- `@ghostty-m2/alpha`
- `@ghostty-m2/beta`
- `@ghostty-m2/gamma`

替换为你真实的 GitHub team 或用户名。

## 5) 创建标签（可选但强烈建议）

你可以用 UI 手动创建，也可以用脚本（需要 gh auth）：
```bash
chmod +x scripts/setup_github_labels.sh
# 这里你可以根据 labels-parallel.yml 逐条创建；或用你们内部 label-sync 工具导入
```

---

完成后，三队只要遵守：
- PR 只能进对应 wave 分支
- main 只能在集成窗口合并
- 冻结面必须双审
- verify.sh 必须全绿

就能稳定并行推进。
