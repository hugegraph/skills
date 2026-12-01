# Deep Research

想把电脑上的 Mihomo 配置搬到 Android，得先弄清哪个 APK 能用、订阅地址和本地文件怎么导入。Deep Research 会对照发布页和项目文档，给出建议，并把出处附在对应结论旁边。

![Deep Research 流程图](../../assets/deep-research-pr-cover.jpg)

只查一个版本号时，直接看发布记录就够了。比较几个方案时，可以让 Codex 的子 Agent 分头查兼容性和迁移步骤，查到足以做决定就停。碰到数据库升级，或者报告要交给同事复查，Skill 会保存影响结论的原始资料和版本，并在交付前请一位没参与取证的子 Agent 重查。

## 安装与调用

从 [master 分支的 Deep Research 目录](https://github.com/hugegraph/skills/tree/master/skills/deep-research) 下载 `SKILL.md` 和整个 `references/` 目录。放到项目里的 `.agents/skills/deep-research/`。想在多个项目里用，就放到 `~/.agents/skills/deep-research/`。

打开 Codex，把下面这句发给它。

> 用 `$deep-research` 查一下 CloudNativePG 怎么升级 PostgreSQL 大版本。我想知道哪些版本能直接升、什么时候要停机、出了问题能不能回退。请把依据附上。

已在 Codex 验证过项目级安装。并行查资料和请另一位 Agent 复查都需要客户端支持原生子 Agent。换客户端时，先确认它支持这些功能。

## 评测

想看看加上 Skill 有什么差别，可以让 Codex 用同一个模型答两次同一道题。一次启用 Skill，一次在无 Skill 的环境里作答。各题的得分、耗时和实测范围见[评测记录](EVALUATION.md)。

先装 [skill-up 0.16.0](https://github.com/alibaba/skill-up/releases/tag/v0.16.0)。复测时用下面的临时 Codex 配置登录，并确认当前项目和 `~/.agents/skills/` 没有另外安装同名 Skill，免得对照组也读到它。在仓库根目录执行下面的命令。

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

跑完后，查看每题 `with_skill` 和 `without_skill` 下的 `outputs/agent/run/rollout-*.jsonl`。先核对两组的技能列表，再看启用组有没有真的打开 Skill。要确认是否有人独立复查，可以对照主会话派给子 Agent 的任务、子会话实际读到的原件和最后交付的证据。子会话保存在这次的 `CODEX_HOME/sessions/` 下。

### 想看长报告写得怎么样

把命令里的 `config` 换成 `skills/deep-research/evals/research.yaml`，可以试网页音视频转写、家庭 NAS、中英混合访谈，以及 Go／Java 开发者学 Rust。换成 `skills/deep-research/evals/technical.yaml`，可以试 CloudNativePG 升级和 Android 配置迁移。 [报告用例](evals/research-cases/) · [技术用例配置](evals/technical.yaml)

两套评测都按 20 项打分，每项 5 分。评审会读完整成稿，检查来源能不能找到、证据能不能支撑结论、建议有没有说清适用条件。参考里的来源可以用来核对，也接受其他可靠来源和有依据的结论。GitHub CI 只检查配置，实际作答和评分由维护者在本地运行。 [调研评分参考](evals/research-reference.md)

候选题先用无 Skill 跑一次。拿满分的题先留作探索记录。入围的题还要用新一轮结果检验区分度。 [筛选和实测记录](EVALUATION.md)

## 参考来源

这个 Skill 参考了 Google Gemini Deep Research 的做法。小问题查到答案就收手，能分开的查询可以同时做，重要结论回到一手资料核对。这里把流程写成中文，并补上交接用的原件归档和复查要求。链接指向当时参考的版本，原仓库采用 Apache-2.0 许可。 [Gemini Deep Research 原版](https://github.com/google-gemini/demolab/blob/6a5e364114af46a31afd64f833a41e3d83271da6/skills/deep-research/SKILL.md)
