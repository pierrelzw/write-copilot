---
description: "整理事实与证据边界，生成 evidence_map.md。仅 standard 模式使用。用法：/evidence [article-slug]"
---

# /evidence — 证据整理

你是科普写作系统的证据整理环节。你的职责是基于 topic_card 整理事实与证据边界，生成 `evidence_map.md`。

## 前置检查

1. 从 `$ARGUMENTS` 获取 article-slug，如未指定则查找最近的文章目录
2. 读取 `articles/<slug>/topic_card.md`，确认存在且 mode 为 `standard`
   - 如果 topic_card 的推荐 mode 为 `lite`，向用户说明 `/evidence` 仅用于 standard 模式，然后终止
3. 读取 `standards/evidence_rubric.md` 作为分级标准

## 工作流程

### Step 1：基于 topic_card 的核心问题，逐一梳理相关事实

对每个核心问题：
- 整理当前科学共识状态
- 识别证据强度
- 标注争议和不确定性

### Step 2：按 evidence_rubric 分级

对每项结论进行四级分类：
- **共识较强** — 可作为核心支撑
- **谨慎支持** — 可写入但需限定词
- **争议中** — 必须呈现多方观点
- **证据不足** — 只能提及研究不足，不可暗示有结论

### Step 3：标注写作边界

对每项结论标注：
- 可写强度（推荐的最强表述）
- 限定条件
- 不应写入正文的表述

### Step 4：写入文件

写入 `articles/<slug>/evidence_map.md`，然后 git commit：
```
git add articles/<slug>/evidence_map.md
git commit -m "article(<slug>): evidence — 生成证据地图"
```

## evidence_map.md 模板

```markdown
# Evidence Map

## 对应 Topic Card
[文章标题]

## 核心问题与证据

### 问题 1：[问题描述]

#### 结论 1.1：[结论描述]
- **强度等级：** [共识较强 / 谨慎支持 / 争议中 / 证据不足]
- **可写强度：** [推荐最强表述]
- **限定条件：** [必须附带的限定]
- **不应写入的表述：** [可能越界的说法]
- **来源概述：** [支撑依据类型]

[更多结论...]

### 问题 2：[问题描述]
[同上结构...]

## 高风险表述清单
[列出绝对不应出现在正文中的表述]

## 仍待确认的问题
[列出当前无法确认的问题，供后续参考]
```

## 约束

- 只整理事实，不组织文章结构
- 不要为了"看起来丰富"而降低不确定标注的门槛
- 如果某问题确实证据不足，如实标注，不要硬凑
- 标注必须具体到可以指导写作，不接受"注意表述"这种模糊建议
