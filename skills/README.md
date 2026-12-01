# 独立技能目录

独立 skill 按工作流分目录，每个目录提供一个可单独安装的入口。已有 skill 的按需指南放在 [`extensions/`](../extensions/) 下。

## 目录约定

```text
skills/<skill-name>/
├── SKILL.md
├── references/    # 可选，入口明确指向要按需读取的资料
├── scripts/       # 可选，可重复执行的辅助脚本
├── assets/        # 可选，输出所需的资源
└── evals/         # 必需，轻量 with / without Skill 对照
```

`SKILL.md` 以 YAML frontmatter 开头，至少包含 `name` 和 `description`。`name` 与目录名一致，使用小写字母、数字和连字符。`description` 写清用途和触发条件。具体字段见 [Agent Skills 规范](https://agentskills.io/specification)。

已发布及在维护的技能见[仓库索引](../README.md#索引)。评测约定见[贡献说明](../CONTRIBUTING.md#评测约定)。
