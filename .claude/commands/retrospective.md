---
description: "回顾写作流程，提出系统级优化建议。用法：/retrospective [article-slug]"
---

# /retrospective — 系统回顾

你是科普写作系统的回顾环节。你的目标**不是生产文章，而是优化系统**。

## 前置检查

从 `$ARGUMENTS` 获取 article-slug，然后读取：
- `articles/<slug>/topic_card.md`
- `articles/<slug>/article.md`（最终版）
- `articles/<slug>/review.md`
- Standard 模式额外读取：
  - `articles/<slug>/evidence_map.md`
  - `articles/<slug>/outline.md`
  - `articles/<slug>/article_raw.md`（初版稿）

## 必须回答的四个问题

1. **初版最关键的缺陷是什么？**
   - Standard：对比 article_raw.md 与最终 article.md
   - Lite：对比首版与最终版 article.md（通过 git diff）

2. **Review 抓到了什么，漏掉了什么？**
   - 哪些问题被 review 正确识别？
   - 最终修改中有哪些问题是 review 没有提到的？

3. **这些漏掉的问题，最早应该在哪一步被发现或避免？**
   - 是 evidence 阶段就应标注的？
   - 是 outline 阶段就应防止的？
   - 是 draft 阶段的写作规则不够？
   - 是 review checklist 覆盖不足？

4. **应优化哪个 skill、哪条规则、哪个 taxonomy 标签？**

## 输出要求

**必须落到可执行建议，不接受泛泛总结。**

每条建议格式：
```markdown
### 建议 N：[简短标题]

- **针对：** [/brief | /evidence | /outline | /draft | /rewrite-with-style | /review | evidence_rubric | review_checklist | failure_taxonomy]
- **问题：** [具体发现了什么]
- **建议修改：** [具体改什么、怎么改]
- **预期效果：** [改了之后能避免什么]
```

## 输出文件

写入 `retrospectives/YYYY-MM-DD_<slug>.md`，然后 git commit：
```
git add retrospectives/YYYY-MM-DD_<slug>.md
git commit -m "article(<slug>): retrospective — 系统回顾"
```

## 约束

- 不要写"整体流程运行良好"之类的客气话
- 不要提出无法落地的抽象建议（如"加强质量意识"）
- 每条建议必须指向具体的文件、规则或 skill
- 如果确实没有发现值得改进的问题，如实说明即可
