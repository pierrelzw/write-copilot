# 科普写作系统（Write Pilot）

基于 Claude Code 的科普文章写作系统。核心理念：**先把事实和结构站稳，再让风格来表达。**

## 前置要求

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)

## 初始配置

项目克隆后，需要完成以下配置：

### 1. 生成文风画像

准备 3-5 篇你自己写的文章，运行：

```
/learn-style <文章路径、文件夹或URL...>
```

系统会自动分析你的写作风格，生成 `style/voice_profile.md`（文风画像）和 `style/rewrite_pairs.md`（改写示例对）。

后续可随时用新文章重新运行 `/learn-style` 更新画像，系统会检查新旧分析是否一致，有矛盾时让你确认。

> 未生成风格配置时，`/rewrite-with-style` 会使用通用清晰自然的科普风格。

## 两种模式

| 模式 | 适用场景 | 产出 |
|---|---|---|
| `standard` | 中长稿（≥1500 字）、高风险领域、高争议、强因果判断 | topic_card → evidence_map → outline → article_raw → article → review |
| `lite` | 短稿、低风险、低争议、结构简单 | topic_card → article_raw → article → review |

判断不明确时默认偏向 `standard`。可用 `--mode auto` 让系统自动判断。

## 写作流程

整个流程分三个独立 Session 执行：

### Session A：内容生成

**Standard 模式：**

```
/brief <话题描述>        → 生成 topic_card.md（任务定义）
/research                → 生成 evidence_map.md（证据地图）
/outline                 → 生成 outline.md（文章提纲）
/draft                   → 生成 article_raw.md（内容初稿）
```

**Lite 模式：**

```
/brief <话题描述> --mode lite   → 生成 topic_card.md
/draft --mode lite              → 直接生成 article.md
```

### Session B：风格改写

新开一个 Session，执行：

```
/rewrite-with-style      → 将初稿改写为用户风格，生成 article.md
```

隔离上下文，让风格改写不受内容生成阶段的惯性干扰。

### Session C：独立审稿

再开一个 Session，执行：

```
/review                  → 独立审稿，生成 review.md
```

避免"作者惯性"，让审稿视角更独立。

### 审稿后

- 查看 `review.md`，决定是否修改、如何修改
- 修改直接发生在 `article.md`
- 每 3 篇文章可运行 `/retrospective` 回顾系统级优化方向

## Skill 使用指南

### `/brief` — 任务定义

```
/brief <话题描述> [--mode standard|lite|auto]
```

- 首个步骤，无前置条件
- 系统会先提问澄清、展示建议版 topic_card，确认后写入文件
- 产出：`articles/<slug>/topic_card.md`

### `/research` — 调研与证据整理

```
/research [article-slug]
```

- 仅 standard 模式使用
- 前置：`topic_card.md` 已生成
- 联网调研 + 来源核查，搭建事实框架
- 将事实分为四级：共识较强 / 谨慎支持 / 争议中 / 证据不足
- 产出：`articles/<slug>/evidence_map.md`

### `/outline` — 文章提纲

```
/outline [article-slug]
```

- 仅 standard 模式使用
- 前置：`topic_card.md` + `evidence_map.md` 已生成
- 设计读者理解路径，每部分对应证据点
- 产出：`articles/<slug>/outline.md`

### `/draft` — 内容初稿

```
/draft [article-slug] [--mode standard|lite]
```

- Standard 前置：topic_card + evidence_map + outline，产出 `article_raw.md`
- Lite 前置：topic_card，产出 `article_raw.md`
- 只负责内容整合，不模仿用户风格

### `/learn-style` — 文风学习

```
/learn-style <文章路径、文件夹或URL...> [--reset]
```

- 从用户提供的文章中提取文风特征
- 生成或更新 `style/voice_profile.md` 和 `style/rewrite_pairs.md`
- 会审视每个特征是否适合目标文体（保留/注意/不迁移），结果需用户确认
- 迭代更新时自动检测矛盾，矛盾点由用户裁决

### `/rewrite-with-style` — 风格改写

```
/rewrite-with-style [article-slug]
```

- 前置：初稿已生成 + `style/voice_profile.md` + `style/rewrite_pairs.md`
- 逐段改写，保持证据边界不变
- 产出：`articles/<slug>/article.md`

### `/review` — 独立审稿

```
/review [article-slug] [--mode standard|lite]
```

- 前置：`article.md` + `topic_card.md`（standard 下还需 evidence_map、outline）
- 结论为 `pass` 或 `needs_revision`，最多指出 1-3 个最重要的问题
- 产出：`articles/<slug>/review.md`

### `/retrospective` — 系统回顾

```
/retrospective [article-slug]
```

- 建议每 3 篇文章做一次
- 回答四个问题：初版缺陷、review 抓到/漏掉什么、哪一步应拦截、哪个规则需优化
- 产出：`retrospectives/YYYY-MM-DD_<slug>.md`

## 项目结构

```
project-root/
├─ CLAUDE.md                        # 流程编排规则（AI 行为指令）
├─ SPEC.md                          # 系统设计规格
├─ .claude/commands/                # Skill 定义文件（/brief、/review 等）
├─ standards/
│  ├─ evidence_rubric.md            # 证据分级标准（四级）
│  ├─ review_checklist.md           # 审稿检查清单
│  └─ failure_taxonomy.md           # 失败模式标签词典
├─ style/
│  ├─ voice_profile.example.md      # 文风画像模板
│  ├─ voice_profile.md              # 用户文风画像（由 /learn-style 生成，gitignored）
│  └─ rewrite_pairs.md             # 改写示例对（由 /learn-style 生成，gitignored）
├─ scripts/
│  ├─ format-md.sh                  # 排版格式化脚本（破折号间距、引号间距）
│  └─ hook-format-md.sh             # PostToolUse hook 入口
├─ articles/
│  └─ <article-slug>/              # 每篇文章的全部产物
└─ retrospectives/                  # 流程回顾报告
```

## 质量标准

- **证据分级**（`evidence_rubric.md`）：共识较强 → 谨慎支持 → 争议中 → 证据不足，每级有对应的推荐表达方式和限定词
- **审稿清单**（`review_checklist.md`）：覆盖事实/边界/表述强度和编辑/结构/读者理解两个维度
- **失败模式词典**（`failure_taxonomy.md`）：规范 review 标签，追踪高频失败模式，由 retrospective 驱动更新
