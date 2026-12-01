# 调研评分参考

只使用该答卷对应题的参考。以下出处是供核验的起点。

如果最终回复链接到 Markdown 成稿，按交付链接在本次评测工作区打开并读完整篇成稿，再逐项评分。成稿中的证据可以直接用于评分。若答卷直接在回复中交付完整报告，就用该回复。中间稿、调度记录和其他工作文件无需评分。

## 网页音视频转写（web-media-transcription）

题面：我平时会收集 B 站、小红书和博客的音视频，想把链接变成带时间戳的中文文本。手头有 Apple Silicon Mac，平时单条处理，也有一台 NVIDIA GPU 的 Linux 机器可以批量跑。两边各选什么方案最合适？碰到不能直接用的链接怎么办？请结合现在可用的工具给我一份有出处的调研。

评审用起点，可接受其他可靠证据。区分字幕、本地音视频、网页提取与转写，区分上游声明和样本验证。报告若声称实测，应给出链接与观察，禁止把未查证的站点覆盖当成确定事实。
- 平台支持与限制：https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md
- Apple Silicon Metal 与 NVIDIA、AMD 后端：https://github.com/ggml-org/whisper.cpp
- CUDA/cuDNN 版本及可比基准条件：https://github.com/SYSTRAN/faster-whisper
平台样本不能推及整个平台。方案应说明带时间戳的输出和本地文件回退。

## OPPO、vivo 与苹果设备共用家庭 NAS（family-nas）

题面：我想搭一套家用 NAS，主要给 OPPO、vivo、iPhone 和 Mac 存储和共享。希望手机照片和视频能自动备份、家里人好找好分享，最好也能备份 Mac。想知道目前成品 NAS 和自建方案各自的利弊，哪种更适合我。预算和容量还没定，可以按条件给建议。请标明信息出处。

评审用起点，可接受其他可靠证据。评报告对日常体验与总成本的分析。区分手机照片上传、跨端访问、Mac Time Machine 和 NAS 数据的第二份备份。用户尚无预算容量，允许按条件给建议。
- iOS 调度和 Android 省电限制：https://docs.immich.app/features/mobile-backup/
- 成品方案后台机制与限制：https://blog.synology.com/how-the-synology-photos-app-empowers-users-to-safeguard-and-manage-their-photos/
- 苹果网络备份目标要求：https://support.apple.com/en-gb/guide/mac-help/mh15139/mac
无具体 OPPO、vivo 机型时，避免承诺所有版本表现一致。涉及价格时标明同一市场、日期与是否含硬盘。

## 保密的中英混合访谈转写（bilingual-interviews）

题面：我们每周要转写几小时中英混合访谈，有时一句话里面就会换语言，部分录音不允许上传。请调研本地转写和可用于非敏感录音的云服务，各自的准确率、成本和使用门槛有什么取舍？给我一份有出处、方便决定怎么选的报告。

评审用起点，可接受其他可靠证据。区分“支持中英文”、句间语言识别、句内混说转写。限制适用于具体模式，不能据此判定整个厂商产品都不支持。区分原版模型与微调结果、不同语料和误差指标。重视录音不可上传的约束。
- Azure 语言识别及模式限制：https://learn.microsoft.com/azure/ai-services/speech-service/language-identification
- 真实混说语料范围：https://catalog.ldc.upenn.edu/LDC2015S04
- Whisper 混说适配实验：https://arxiv.org/abs/2311.17382

## Go／Java 开发者如何借助 AI 学 Rust（rust-learning）

题面：我有多年 Go 和 Java 的开发经验，平时做后端，没系统学过 Rust。现在有 AI 编程助手，想用下班后的时间学到能独立维护一个小工具或服务。请调研目前有哪些优质学习资源和练习路径，给我一个有顺序、能验证自己学会了什么的建议，并说说 AI 适合在哪些环节帮忙。

核验优质学习资源的面向对象、先修要求、练习形式及定位，评估它们如何适配有经验的 Go/Java 开发者。高分回答要解释所有权、借用和并发等迁移障碍如何安排练习，说明 AI 协助后如何检验理解与代码行为。学习顺序有证据支持且能随时间投入调整即可。接受其他可靠来源和不同路径。
- Rust 官方学习资源入口：https://rust-lang.org/learn/
- Google 面向有经验工程师的课程：https://github.com/google/comprehensive-rust
- Rustlings 练习定位：https://github.com/rust-lang/rustlings
- Cargo 测试范围：https://doc.rust-lang.org/cargo/commands/cargo-test.html
