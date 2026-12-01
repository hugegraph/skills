# 贡献说明

先确定条目的入口。用户能单独选择调用的流程放在 [`skills/`](skills/README.md)。给现有 skill 增加的工作流或参考资料放在 [`extensions/`](extensions/)，并写明如何接入和恢复。

- 从 `master` 创建工作分支并提交 PR。在仓库首页更新索引，写明安装方式、调用入口和适用客户端。
- 用新项目验证安装，再用一个代表性的真实请求检查产物。扩展同时核对技能选择器、原有用途和回滚。说明已验证的客户端和需要单独验证的能力。
- 修改已有行为时给出一个对照例子，记录源材料和输出如何核对。复用的文本、脚本或资产随 skill 注明来源及许可。
- 示例使用公开或已授权的材料。安装包只带运行所需文件和来源说明。
- 安装说明和入口指向 `master`。提交验证或试用反馈时，可以记录实际使用的提交号。

## 评测约定

各条目在自己的 `evals/` 目录维护用例、样本和判据。仓库用 [`skill-up.lock`](skill-up.lock) 锁定 CLI 版本和 CI 下载校验值。仓库级入口需要 Ruby，条目的额外运行依赖以各自的复跑说明为准。各条目也可使用自己的入口单独运行。

```sh
scripts/eval list
scripts/eval validate
scripts/eval validate skills/deep-research
scripts/eval run skills/deep-research --suite technical
```

- 独立 Skill 在 `evals/eval.yaml` 提供默认对照，使用 `benchmark.enabled: true`。额外套件可放在 `evals/` 下的其他 YAML 文件里。对照组使用同一份自然任务提示、输入、引擎和判据，分别启用和停用待评测的 Skill。
- 扩展提供 `evals/run.sh --validate`，使用本地数据准备并校验配置，真实评测的参数和宿主依赖由扩展自己声明。评估扩展收益时，固定宿主和评测输入，只切换扩展。有需要时再用真实样本做人工对照。
- PR CI 调用同一个 `scripts/eval validate`，检查配置及其本地引用。此步骤无需模型凭据、补丁下载或真实评测。涉及模型、联网或人工判断的评测由维护者单独运行。PR 写清结果、差异和验证范围，公开报告使用摘要或可分享的证据链接。
