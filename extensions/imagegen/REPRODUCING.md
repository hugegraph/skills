# 复跑配图评测

评测目录包含此前跑过的 30 个公开 PR 用例，其中 25 例静态图、5 例 GIF。快速回归只选其中的 #880 和 #3418，便于集中检查中文排版、状态标注和循环。每个用例仅使用一句自然请求。固定补丁、技能选择、交付位置和格式要求由评测环境准备。

## 离线校验

安装仓库根目录 [`skill-up.lock`](../../skill-up.lock) 指定的版本，再用 Python 3 和 Ruby 运行下面的命令。校验覆盖完整 30 例，包括清单、用例 ID、夹具路径、判定脚本和生成的配置。此步骤能离线运行，无需安装宿主 `imagegen` 或登录 Codex。

```sh
bash extensions/imagegen/evals/run.sh --validate
```

## 运行

需要锁定版本的 `skill-up`、支持原生生图和子线程的 Codex CLI `0.172.0`、已登录的 Codex 文件凭据、可访问 GitHub 的 `gh`，以及 `python3` 可导入的 Pillow `12.2.0`。

从仓库根目录执行，将 `imagegen_skill` 改为实际安装的 `imagegen` 目录，其中应有 `SKILL.md`。每次实跑使用一个新的报告目录。

```sh
imagegen_skill=/path/to/imagegen

# 两例快速回归，生成并收集 GIF
quick_results=$(mktemp -d)
bash extensions/imagegen/evals/run.sh --suite quick "$imagegen_skill" "$quick_results"

# 预览完整套件的选例，从 GitHub 获取固定补丁
bash extensions/imagegen/evals/run.sh --suite full --dry-run "$imagegen_skill" "$(mktemp -d)"

# 复跑全部 30 例，再查看生成的 PNG 和 GIF
full_results=$(mktemp -d)
bash extensions/imagegen/evals/run.sh --suite full "$imagegen_skill" "$full_results"
find "$full_results" -path '*/outputs/workspace/output/*' -type f -print
```

运行器拷贝宿主技能到临时目录，接入当前 checkout 的指南并隔离配置。Codex 文件凭据可通过 `IMAGEGEN_CODEX_AUTH_FILE` 指定。对照两版时固定宿主技能、引擎、样本、请求和展示尺寸，并保留报告中的 `inputs.json` 以核对输入摘要。维护样本时在[样本表](evals/cases.tsv)中记录公开 PR 比较范围和介质，再添加一句自然请求及用例说明。输出报告保存在仓库外。

只复跑指定样本时可重复传 `--case`，例如 `--suite full --case server-3390 --case toolchain-880-gif-1`。

## 复看产物

自动检查每例的两份不同成品及其格式，并在运行结束后重新检查已归档的图像。GIF 另外检查帧数、帧内容、帧时长和无限循环标记。在实际展示宽度下，将成品用随机中性编号并排展示。GIF 在浏览器播放一整轮，再记录「优选」「差不多」或「均不合适」及理由，最后揭晓来源。

| 快速回归样本 | 人工验收重点 |
| --- | --- |
| [Toolchain #880](https://github.com/apache/hugegraph-toolchain/pull/880) | 现有顶点的误删风险、已确认写入和未收到回执的区别。检查中文关键字和数字在并排时是否清楚。 |
| [Server #3418](https://github.com/apache/hugegraph/pull/3418) | 本地引擎和 PD 引用都清零才退役。节点旁应区分逻辑退役与删除 Pod 或卷前的独立核验。 |

## 验证范围

公开评测使用同一批 PR 和介质，从固定提交范围取公开补丁。#3390、#880 GIF 和 #3418 的一句话请求明确了主题，其余请求沿用历史措辞。运行使用 Codex 标准工作区权限，该模式可能允许读取工作区外的文件，请使用可信的宿主技能和补丁。自动判定覆盖成品结构。美观度、表达差异和实播表现由人工确认，验证原生调用和实际并行需要独立的调用日志与起止时间。 [盲评结论](PROVENANCE.md#并行出图与-gif-盲评)
