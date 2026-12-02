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

### 新增一个 Skill

在仓库根目录启动 Agent，复制下面的提示词，替换 Skill 名称、目录和任务目标。

```text
请在这个仓库新增「速蹬任务」Skill，目录用 skills/quick-task/，把一句话目标整理成按优先级排列、可以马上开始的待办清单。按 CONTRIBUTING.md 提供安装和调用示例，准备有无 Skill 的对照用例，并运行仓库校验。环境能调用评测模型时再跑对照，最后说明改动、实测结果和未验证项。
```

如果要引入已有的 Skill，在提示词里附上来源链接或本地路径，并说明哪些行为要保留。

![新增 Skill 的流程，从描述目标到编写技能和评测、校验配置并提交 PR](assets/add-a-skill.png)

<details>
<summary>查看操作动图</summary>

![从自然语言请求到新增独立 Skill、准备评测和提交 PR](assets/add-a-skill.gif)

</details>

[贡献说明与评测约定](CONTRIBUTING.md) · [Apache-2.0 许可](LICENSE)
