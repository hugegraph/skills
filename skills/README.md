# 独立技能目录

独立 skill 按工作流分目录，每个目录提供一个可单独安装的入口。已有 skill 的按需指南放在 [`extensions/`](../extensions/) 下。

## 目录约定

```text
skills/<skill-name>/
├── SKILL.md
├── references/    # 可选，入口明确指向要按需读取的资料
├── scripts/       # 可选，可重复执行的辅助脚本
└── assets/        # 可选，输出所需的资源
```

`SKILL.md` 以 YAML frontmatter 开头，至少包含 `name` 和 `description`。`name` 与目录名一致，使用小写字母、数字和连字符。`description` 写清用途和触发条件。具体字段见 [Agent Skills 规范](https://agentskills.io/specification)。

## 当前目录

独立技能发布后会列在 [仓库索引](../README.md#索引)。现可试用的 PR 配图流程通过 [imagegen 扩展](../extensions/imagegen/README.md) 接入现有入口。

### Deep Research

[深度调研](deep-research/SKILL.md) 适用于需要交叉核验来源的技术选型、对比和研究报告。

从 [`master` 分支](https://github.com/hugegraph/skills/tree/master/skills/deep-research) 下载或克隆仓库后，把整个 `skills/deep-research` 目录复制到项目根目录的 `.agents/skills/`，或复制到 `~/.agents/skills/` 供多个项目使用。保留 `references/` 子目录。

在 Codex 中用 `$deep-research` 指定技能，例如「用 `$deep-research` 调研 CloudNativePG 的 PostgreSQL 大版本升级路径，核对版本兼容、停机条件和回退限制」。已在 Codex 验证。并行取证和独立复核依赖宿主提供原生子 Agent，其他客户端的发现机制和并行能力需单独验证。
