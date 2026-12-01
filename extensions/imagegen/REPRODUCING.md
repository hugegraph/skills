# 复跑并行配图

评测提供两个公开 GIF 样本。需要 `skill-up 0.16.0`、支持原生生图和子线程的 Codex CLI `0.172.0`、已登录的 Codex 文件凭据、可访问 GitHub 的 `gh`，以及 `python3` 可导入的 Pillow `12.2.0`。

## 运行

从仓库根目录执行。按实际安装位置修改 `imagegen_skill`，使它指向带 `SKILL.md` 的完整 `imagegen` 目录。

```sh
imagegen_skill="$HOME/.codex/skills/imagegen"
imagegen_results=$(mktemp -d)

# 可选，验证配置并确认只选择以下两个用例
bash extensions/imagegen/evals/run.sh --dry-run "$imagegen_skill" "$imagegen_results"

# 使用同一目录下的指南，生成并收集实际 GIF
bash extensions/imagegen/evals/run.sh "$imagegen_skill" "$imagegen_results"
find "$imagegen_results" -path '*/outputs/workspace/output/*.gif' -print
```

如 Codex 文件凭据不在默认位置，可用 `IMAGEGEN_CODEX_AUTH_FILE` 指定。运行器在临时目录组合 `imagegen` 与当前 checkout 的指南，从 GitHub 取固定提交范围的补丁，并隔离 Codex 配置。对照运行时保留报告中的输入摘要，并记录 `git rev-parse HEAD`。固定源码范围保存在[运行器](evals/run.sh)，请求与样本信息保存在[用例](evals/cases/)。

## 复看产物

运行器检查每例是否交付两份不同的 GIF，并核对帧数、时长、帧内容和无限循环标记。把下载的成品用随机中性编号并排，在浏览器实际播放一整轮。以预期展示宽度检查字形和状态标签，记录「优选」「差不多」或「均不合适」及理由，再揭晓来源。

| 样本 | 人工验收重点 |
| --- | --- |
| [Toolchain #880](https://github.com/apache/hugegraph-toolchain/pull/880) | 现有顶点的误删风险、已确认写入和未收到回执的区别。检查中文关键字和数字在并排时是否清楚。 |
| [Server #3418](https://github.com/apache/hugegraph/pull/3418) | 本地引擎和 PD 引用都清零才退役。节点旁应区分逻辑退役与删除 Pod 或卷前的独立核验。 |

对比两版指南时分别从干净 checkout 运行，固定宿主技能、补丁、请求、客户端版本和展示尺寸。新增样本时记录 PR 比较范围、固定请求和人工验收重点。保留报告和原始成品，避免把生成文件提交进仓库。

## 验证范围

公开评测使用同一提交范围的原始公开补丁，自动验证 GIF 成品的结构。生成过程用提示指定补丁来源，运行在 Codex 标准工作区权限下。该模式可能允许读取工作区外的文件，复测时使用可信的宿主技能和补丁。美观度、表达差异和播放观感由人工确认。验证原生出图或实际并行还需要两条独立的原生工具日志与起止时间。

历史评测在本地使用 `skill-up 0.16.0` 和专用适配器，输入经筛选，额外保留原生图、两路计时和组帧文件。历史命令 `bash run.sh B-motion-clarity --parallelism 2 -v` 适用于那次工作区。 [历史盲评结论](PROVENANCE.md#并行出图与-gif-盲评)
