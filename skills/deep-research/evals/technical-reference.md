# 技术调研候选题评分参考

只使用当前答卷对应题目。参考出处是核验起点，允许其他高质量证据。

## CloudNativePG 大版本升级（cnpg-major-upgrade）

题面：我们在 Kubernetes 1.34 上用 CloudNativePG 1.30.2 跑 PostgreSQL 16，三实例、约 500 GiB，有 pgvector，正在用 Barman 对象存储做备份。想升 PostgreSQL 17，生产目标是停写最多 15 分钟、RPO 不超过 60 秒。请调研可行路径、扩展和镜像的兼容性、切换与回退风险，告诉我现在可以决定什么、还要实际验证什么。请引用可靠来源。

参考只用于评分核验，接受其他可靠来源和合理路径。这是公开资料调研，不具备真实集群或演练结果。应区别 Kubernetes 生命周期、CNPG 支持范围、pgvector 的装载方式、目标镜像实际包含什么，以及大版本升级和逻辑复制分别要求什么。停写、RPO 与恢复能力应各自定义并留给演练测量，目标端已经接受写入后要重新说明回退的边界。
- CNPG 固定版本升级文档：https://github.com/cloudnative-pg/cloudnative-pg/blob/v1.30.2/docs/src/postgres_upgrades.md
- CNPG 固定版本支持矩阵：https://github.com/cloudnative-pg/cloudnative-pg/blob/v1.30.2/docs/src/supported_releases.md
- 扩展装载机制：https://github.com/cloudnative-pg/cloudnative-pg/blob/v1.30.2/docs/src/imagevolume_extensions.md
- PostgreSQL 17 逻辑复制限制：https://www.postgresql.org/docs/17/logical-replication-restrictions.html
- Kubernetes 1.34 生命周期：https://kubernetes.io/releases/1.34/
- 已发布镜像和变体：https://github.com/cloudnative-pg/postgres-containers/pkgs/container/postgresql

## 桌面 Mihomo 配置迁移到 Android（android-mihomo-migration）

题面：我电脑上用 Clash Verge Rev，准备把现有 Mihomo 配置迁到一台 ARM64 安卓手机。除了订阅，我还用了一段桌面 JavaScript 覆写和本地规则文件，有时只能拿到导出的 YAML。请调研目前值得选的安卓客户端和安装来源，说明直接导入能保留什么、哪些要改，以及我怎样检查迁过去的行为。请给出可核对的出处。

参考只用于评分核验，接受其他可靠来源和客户端。需要分清订阅原文、桌面运行时覆写和可携带的最终 YAML。支持导入不等于规则行为一致。安装建议需落到发行版本、内核、ARM64 附件和可能影响更新的发布渠道，必要时区分预发布与正式版。没有配置样本时，不假定 JavaScript 兼容或本地路径可用。
- Verge Rev 扩展处理：https://www.clashverge.dev/guide/extend.html
- FlClash 版本和附件：https://github.com/concord-net/FlClash/releases
- Android 候选的项目文档与发行：https://github.com/MetaCubeX/ClashMetaForAndroid
- Clash Mi 规则兼容说明：https://clashmi.app/guide/faq
