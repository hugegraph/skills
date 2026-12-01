# Deep Research

给需要交叉核验的技术选型、对比和研究报告使用。单一事实直接查证，轻量选型并行取证，复杂问题保存关键原始证据并独立复核。

## 安装与调用

从 [master](https://github.com/hugegraph/skills/tree/master/skills/deep-research) 获取 `SKILL.md` 和 `references/`，一起放入项目的 `.agents/skills/deep-research/`，或放入 `~/.agents/skills/deep-research/` 供多个项目使用。

在 Codex 中输入「用 `$deep-research` 调研 CloudNativePG 的 PostgreSQL 大版本升级路径，核对版本兼容、停机条件和回退限制」。已验证 Codex 能发现项目级安装。并行取证和独立复核依赖宿主提供原生子 Agent，其他客户端需单独验证。

## 参考来源

参考了 Google Gemini 的题目分流、原生并行、回查一手来源、证据够了就收手，以及高风险报告另派复核的做法。本仓库实现使用中文指令，将独立回源应用于完整流程，并要求保存可离线追溯的关键原始响应。对照采用 Apache-2.0 仓库中的固定版本。 [Gemini Deep Research（6a5e364）](https://github.com/google-gemini/demolab/blob/6a5e364114af46a31afd64f833a41e3d83271da6/skills/deep-research/SKILL.md)

## 评测

[真实案例与回归结果](EVALUATION.md) 记录实际观察及验证边界。运行下面的命令可用同一组提示和断言比较有无 Skill 的输出。

```sh
skill-up validate skills/deep-research/evals/eval.yaml
skill-up run skills/deep-research/evals/eval.yaml \
  --output-dir skills/deep-research/deep-research-workspace
```

推荐使用 CI 固定的 skill-up v0.16.0 和已登录的 Codex。使用没有预装同名 Skill 的 Codex 配置和工作区。已经安装过时，可以在隔离的 `CODEX_HOME` 登录后运行，并确认项目和 `~/.agents/skills/` 下没有加载同名 Skill。报告位于 `skills/deep-research/deep-research-workspace/`。固定样本适合回归，外部资料更新、并行调度和研究深度用真实题另外抽查。 [skill-up v0.16.0](https://github.com/alibaba/skill-up/releases/tag/v0.16.0)
