# Deep Research

给需要交叉核验的技术选型、对比和研究报告使用。单一事实直接查证，轻量选型并行取证，复杂问题保存关键原始证据并独立复核。

![Deep Research 流程图：单事实查证来源，轻量选型并行核对，深度调研留存原件与版本并独立复核。](../../assets/deep-research-pr-cover.jpg)

## 安装与调用

从 [master](https://github.com/hugegraph/skills/tree/master/skills/deep-research) 获取 `SKILL.md` 和 `references/`，一起放入项目的 `.agents/skills/deep-research/`，或放入 `~/.agents/skills/deep-research/` 供多个项目使用。

在 Codex 中输入「用 `$deep-research` 调研 CloudNativePG 的 PostgreSQL 大版本升级路径，核对版本兼容、停机条件和回退限制」。已验证 Codex 能发现项目级安装。并行取证和独立复核依赖宿主提供原生子 Agent，其他客户端需单独验证。

## 参考来源

参考了 Google Gemini 的题目分流、原生并行、回查一手来源、证据够了就收手，以及高风险报告另派复核的做法。本仓库实现使用中文指令，将独立回源应用于完整流程，并要求保存可离线追溯的关键原始响应。对照采用 Apache-2.0 仓库中的固定版本。 [Gemini Deep Research（6a5e364）](https://github.com/google-gemini/demolab/blob/6a5e364114af46a31afd64f833a41e3d83271da6/skills/deep-research/SKILL.md)

## 评测

[评测记录](EVALUATION.md) 包含逐题结果和真实案例的验证范围。从仓库根目录执行。先安装仓库固定的 [skill-up v0.16.0](https://github.com/alibaba/skill-up/releases/tag/v0.16.0)，在空的 Codex 配置目录登录。确认项目及 `~/.agents/skills/` 中没有预装同名 Skill。

```sh
(
  set -eu
  test "$(skill-up --version)" = "skill-up version $(cat .skill-up-version)"
  config=skills/deep-research/evals/eval.yaml
  skill-up validate "$config"
  CODEX_HOME=$(mktemp -d)
  export CODEX_HOME
  echo "本次会话目录 $CODEX_HOME"
  codex login
  skill-up run "$config" --model gpt-6.2-sol \
    --output-dir skills/deep-research/deep-research-workspace
)
```

在每题 `without_skill/outputs/agent/run/rollout-*.jsonl` 的初始技能列表中核对没有 `deep-research` 条目；对照 `with_skill` 同一位置的项目级条目。独立复核需同时查看父会话的委派记录、子会话读取的原件和最终证据目录。子会话保存在此次 `CODEX_HOME/sessions/`。CI 只校验配置，维护者手动运行模型对照。

## 调研报告质量评测

[调研用例](evals/research-cases/)覆盖网页音视频转写、家庭 NAS、中英混合访谈和 Go／Java 开发者借助 AI 学 Rust。评审只读成稿和[评分参考](evals/research-reference.md)。20 条语义标准每条 5 分，分别衡量来源与引用、核验与证据判断、覆盖和取舍、综合判断及表达。参考资料提供核验起点，同等可靠的来源和其他合理结论都可以得分。

沿用上文的 skill-up 版本检查与独立登录目录，将命令中的 `config` 改为 `skills/deep-research/evals/research.yaml`。这套题允许公开联网，模型作答和 `agent_judge` 都在本地手动运行。CI 校验评测套件的配置。候选题先用无 Skill 试跑，满分的题留作探索记录。从同一批试跑筛选后，需要新一轮数据才能评价保留题的区分度。

[技术对照套件](evals/technical.yaml) 包含 CloudNativePG 大版本升级和桌面 Mihomo 配置迁移两题。它沿用同一套 20 项标准，并允许评审读取工作区里的完整成稿。
