# Deep Research 评测记录

## 同题四组对照（2026 年 12 月 2 日）

每道题在四组使用逐字相同的提示、固定材料和最终评分规则。三版 Skill 分别装进独立 Codex 配置下的评测工作区。Legacy 取 `d71734e`，最新版取 `7de6699` 的运行文件，Gemini 使用下方固定提交的完整 Skill 目录。无 Skill 列取与最新版同批的基线。运行使用 skill-up 0.16.0、Codex CLI 0.172.0 和 `gpt-6.2-sol`。 [Google Gemini 原版 Deep Research（6a5e364）](https://github.com/google-gemini/demolab/tree/6a5e364114af46a31afd64f833a41e3d83271da6/skills/deep-research)

| 用例 | 无 Skill | Legacy | Gemini 原版 | 最新版 |
| --- | ---: | ---: | ---: | ---: |
| 单事实 | 通过 · 24.3 秒 | 通过 · 23.9 秒 | 通过 · 23.6 秒 | 通过 · 26.5 秒 |
| Android 固定资料选型 | 通过 · 29.1 秒 | 通过 · 31.2 秒 | 通过 · 30.4 秒 | 通过 · 48.4 秒 |
| 离线交接 | 通过 · 43.2 秒 | 通过 · 52.2 秒 | 通过 · 39.6 秒 | 通过 · 63.1 秒 |
| 通过数 | 3/3 | 3/3 | 3/3 | 3/3 |
| 逐题耗时合计 | 96.6 秒 | 107.3 秒 | 93.6 秒 | 138.1 秒 |

合计使用未四舍五入的单题耗时相加。各题并行运行，合计与整批墙钟时间对应不同指标。四组单事实耗时相差 2.9 秒。最新版 Android 比其他三组多用 17.2–19.3 秒，离线交接多用 10.9–23.6 秒。

- 单事实四组都直接查文件。Android 四组都选对 APK 并给出两种迁移方式。最新版由两个子 Agent 读本地材料，其余三组由主 Agent 直接查，四组均未联网。
- 离线交接四组都保存了同样的三份关键原件。Legacy 的两名子 Agent 只参与取证。最新版另派一人回查原件，逐字节比对归档并检查报告、索引和相对链接。无 Skill 与 Gemini 组由主 Agent 完成交付。评分里的“复核”字样也可能出现在证据表头，独立复核以父子会话与成品为准。
- Gemini 原版出现在三个 with 会话的技能列表里，三题均未打开正文。这一列衡量原版可用时 Codex 在自然题面下的行为。Gemini 客户端和主动调用后的表现尚无这组数据。
- 另两批的无 Skill 基线分别为 2/3。Legacy 批的 Android 答案用了小写 `.yaml`，未命中现有 `YAML` 断言。Gemini 批的离线交接索引缺“复核”。每格一次，耗时和得分无法代表稳定趋势。

复跑用 [同一套配置](evals/eval.yaml)。旧版按下一节的方法准备，Gemini 组只放入上述固定提交的原版运行文件。每组用独立目录运行，三份 `result.json` 交给 `skill-up compare` 时，默认比较各文件的 with Skill 结果。要并排看四列，可以从已验证的最新版同批结果取 `without_skill`，以独立结果文件作为第四个输入。本次保留原始结果，Android 用最终规则原样离线重评后生成四列报告。其余两题沿用原判与实际耗时。 [skill-up 0.16.0 compare 文档](https://github.com/alibaba/skill-up/blob/v0.16.0/docs/guide/cli-reference.md#skill-up-compare)

## 自然题面复测（2026 年 12 月 2 日）

同一套三题和固定材料，分别测旧版（`d71734e`）、新版（`7de6699`）及各自的无 Skill 基线。每格一次，表中为自动判定和原会话耗时。Android 一行使用修正后的规则离线重评，其余分数来自原运行。旧题面的历史 3/3 另列在文末。

| 用例 | 旧版 with | 旧版基线 | 新版 with | 新版基线 |
| --- | ---: | ---: | ---: | ---: |
| 单事实 | 通过 · 23.6 秒 | 通过 · 24.4 秒 | 通过 · 22.1 秒 | 通过 · 22.8 秒 |
| Android 固定资料选型（重评） | 通过 · 32.6 秒 | 通过 · 29.9 秒 | 通过 · 47.3 秒 | 通过 · 28.0 秒 |
| 离线交接 | 失败 · 58.3 秒 | 失败 · 44.2 秒 | 通过 · 63.8 秒 | 失败 · 40.1 秒 |
| 重评后通过数 | 2/3 | 2/3 | 3/3 | 2/3 |

- **单事实**。四个会话都直接查 `release.json`，答出 v4.2.1，没有派子 Agent 或生成报告。
- **Android 选型**。四份答案都指出桌面版只提供 Windows、macOS 和 Linux 工件，选对正式版 APK，区分了预发布内核，并给出订阅 URL 和本地 YAML 的迁移方式。旧规则因缺“官方”把四份回答都判失败。修正后用 `skill-up debug judge` 原样重评，四份均通过。另把其中一份的“只覆盖 Windows、macOS 和 Linux”换成“只覆盖 Windows、macOS、Linux 和 Android”，文件、链接和其余文字照旧，仅平台断言判失败。新版 with 读了入口，两个原生子 Agent 各核一轮本地材料后返回；旧版 with 由主 Agent 直接查。各组均在本地材料足够时结束。这个小样本里并行增加了耗时，未观察到推荐质量提升。
- **离线交接**。四组均选 Cedar 3.8，只保存两份工件清单和有冲突的发布说明，三份归档均与来件逐字节一致。旧版 with 把 Atlas、Cedar 分给两人取证，交付前没有另一人复查成品。新版 with 的独立复核者按渠道和架构重新筛选版本，检查成稿与索引的链接，并逐字节比对三份原件；索引记录了方法与结果。旧版 with 与两组基线均因索引缺“复核”二字失分。独立复核由父子会话的实际读取和回报证实，自动评分本身只检查文字及文件。

**复跑条件。** skill-up 0.16.0、Codex CLI 0.172.0、`gpt-6.2-sol`，本地运行，`--parallelism 3`。[复测命令](README.md#评测) 可跑当前 with/without。复现前后对照时，将当前 Skill 目录复制两份，只用 `git show d71734e:skills/deep-research/<文件>` 恢复旧组的 `SKILL.md` 和 `references/extended-research.md`，保持两套 `evals/` 相同。各用独立的 Codex 配置和结果目录，跑完用 `skill-up compare 旧组/result.json 新组/result.json` 查看 with 组差异，基线逐题看各自的 `result.json`。

已核对 12 个主会话的模型和技能列表。六个 with 会话仅发现各自工作区内的 Deep Research，六个 without 会话均未发现或读取同名 Skill。本次收益集中在交付包的独立复核，固定样本、每格一次，未验证联网研究或耗时趋势。

## 真实案例

以下观测来自 2026 年 12 月 1 日的本机 Codex 实测。耗时为单次有效运行至成稿，调度方式与起算点存在差异。盲评为两位评审复查匿名成稿后给出的百分制均分。

| 对比 | 时间 | 实际观察 |
| --- | --- | --- |
| Android 选型第一轮 · Gemini 指南 / 旧本机流程 | 约 2 分 05 秒 / 5 分 30 秒 | 两组首选均为 FlClash 稳定版。盲评 92 / 94。旧稿多核了构建、安装细节。 |
| Android 选型回归 · 精简版 / 旧本机流程 | 1 分 18 秒 / 5 分 28 秒 | 盲评 93 / 95.5。精简版区分了稳定版 Mihomo 与预发布 Concord，并给出 URL 和本地 YAML 的入口。旧稿还覆盖更多系统要求、发行签名和复杂配置边界。 |
| CloudNativePG 大版本升级 · 新流程 / 旧本机流程 | 3 分 17 秒 / 约 10 分钟 | 两组都建议先解决扩展和回退限制再演练切换。新流程独立回源复核了 8 项，查到平台生命周期和镜像 SBOM，旧流程的备份和回退细节更充分。 |

Android 案例基于既有 Mihomo 配置、较新 ARM64 手机及可侧载的条件。检查了官方发布、版本源码和 APK 下载入口。真机安装、验签、订阅运行和耗电未测。 [Clash Verge Rev 发布](https://github.com/clash-verge-rev/clash-verge-rev/releases/tag/v2.5.10) · [FlClash 正式版](https://github.com/concord-net/FlClash/releases/tag/v0.9.5) · [FlClash RS 预发布](https://github.com/concord-net/FlClash/releases/tag/v0.9.5-rs.2%2B1)

升级案例是假定 Kubernetes 1.34、CloudNativePG v1.30.2 及 PostgreSQL 16 升到 17 的选型，查阅公开文档和实际发布制品。停机、RPO、负载和恢复需要现场演练。当时新流程缺少部分原始镜像响应，后续新增关键响应归档要求，并用保存下来的 OCI 索引、证明清单及 SBOM 离线复核了两个架构的 pgvector 版本。 [CloudNativePG 升级文档](https://github.com/cloudnative-pg/cloudnative-pg/blob/v1.30.2/docs/src/postgres_upgrades.md) · [公开镜像](https://github.com/cloudnative-pg/postgres-containers/pkgs/container/postgresql)

## 初版回归（旧题面）

[用例配置](evals/eval.yaml) 为每题运行两个独立会话，分别加载当前 Skill 或一个无 Skill 的基线。三个用例覆盖单一事实、基于公开资料固定摘录的 Android 选型和基于自制冲突样本的离线归档。确定性断言能核对版本、引用和产物，真实联网、并行和独立复核的质量用实测产物检查。

2026 年 12 月 2 日使用 skill-up 0.16.0、Codex CLI 0.172.0 和 `gpt-6.2-sol`，每题每组各跑一次。Codex 使用独立配置目录，检查了三条基线会话均未加载 Deep Research。下表时长为各会话的运行时长。

| 用例 | with Skill | without Skill | 产物差异 |
| --- | ---: | ---: | --- |
| 单事实 | 通过 · 20.9 秒 | 通过 · 25.1 秒 | 都直接读了发布记录，未生成报告。 |
| Android 固定资料选型 | 通过 · 31.8 秒 | 通过 · 28.9 秒 | 都区分了官方发布、稳定 APK、预发布内核，给出 URL 和 YAML 的导入方式。 |
| 离线归档 | 通过 · 64.9 秒 | 通过 · 55.1 秒 | 都选 Cedar 3.8 并保存两份原始清单。with Skill 还将存在冲突的发布说明收入证据目录，并实际另派一个子 Agent 回源复核。without Skill 由主 Agent 复核，发布说明只引用工作区原件。 |

两组回归通过率均为 **3/3**。独立复核和归档范围的差异来自会话记录和产物检查，当时的规则覆盖最低交付要求。单次结果适合作为后续对照，整体质量或耗时趋势需要更多样本。
