# 科普写作系统（Write Pilot）

基于 Claude Code 的科普文章写作系统。核心理念：**先把事实和结构站稳，再让风格来表达。**

## 前置要求

- [Claude Code](https://docs.anthropic.com/en/docs/claude-code)

## 初始配置

项目克隆后，需要完成以下配置：

### 1. 填写文风画像

编辑 `style/voice_profile.md`，填写以下内容：

- **整体风格**：基本语气、节奏、态度（如"理性而温和，口语化，尊重读者智商"）
- **语言偏好**：常用词汇、避免的词汇、标点习惯
- **结构偏好**：段落长度、开头风格、收尾风格
- **禁忌**：不要做什么（如"不用感叹号制造惊讶感，不用流行语堆砌"）

### 2. 填写改写示例对

编辑 `style/rewrite_pairs.md`，提供 5-10 组 before/after 示例：

- **Before**：典型 AI 输出
- **After**：你改写后的版本
- **关键改动**：改了什么、为什么改

优先收集"AI 风格最不像你"的段落作为示例。

> 未填写风格配置时，`/rewrite-with-style` 会使用通用清晰自然的科普风格。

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
/evidence                → 生成 evidence_map.md（证据地图）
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

### `/evidence` — 证据地图

```
/evidence [article-slug]
```

- 仅 standard 模式使用
- 前置：`topic_card.md` 已生成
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
│  ├─ voice_profile.md              # 用户文风画像（需填写）
│  └─ rewrite_pairs.md             # 改写示例对（需填写）
├─ articles/
│  └─ <article-slug>/              # 每篇文章的全部产物
└─ retrospectives/                  # 流程回顾报告
```

## 质量标准

- **证据分级**（`evidence_rubric.md`）：共识较强 → 谨慎支持 → 争议中 → 证据不足，每级有对应的推荐表达方式和限定词
- **审稿清单**（`review_checklist.md`）：覆盖事实/边界/表述强度和编辑/结构/读者理解两个维度
- **失败模式词典**（`failure_taxonomy.md`）：规范 review 标签，追踪高频失败模式，由 retrospective 驱动更新
