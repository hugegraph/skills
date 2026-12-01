# Dev Skills

供开发者共享和维护 Agent Skills 及工作流扩展。

## 索引

| 条目 | 类型 | 用途 |
| --- | --- | --- |
| [深度调研](skills/deep-research/README.md) | 独立 skill | 交叉核验技术选型和复杂问题，小题轻量并行，大题留档并独立复核。 |
| [Codex 技术改动配图](extensions/imagegen/README.md) | `imagegen` 扩展 | 用图解释 PR、MR 或本地提交里的改动，按内容判断是否适合 GIF。 |

## 评测

按 [版本锁](skill-up.lock) 安装 [skill-up](https://github.com/alibaba/skill-up/releases) 后，在仓库根目录运行 `scripts/eval list` 查看条目，用 `scripts/eval validate` 校验全部评测配置。也可以指定单个条目，例如 `scripts/eval validate extensions/imagegen`。校验需要 Ruby，ImageGen 的准备器还需要 Python 3。

用 `scripts/eval run <条目> [参数]` 运行指定评测。各条目自行说明运行所需的引擎、凭据和输入。 [评测约定](CONTRIBUTING.md#评测约定)

## 贡献

独立技能放在 [`skills/`](skills/README.md)，接入已有技能的扩展放在 [`extensions/`](extensions/)。

[贡献说明与评测约定](CONTRIBUTING.md) · [Apache-2.0 许可](LICENSE)
