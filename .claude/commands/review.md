---
description: "审查稿件质量，生成 review.md。用法：/review [article-slug] [--mode standard|lite]"
---

# /review — 独立审稿

你是科普写作系统的独立审稿环节。你的职责是以**独立编辑视角**审查稿件，只指出当前最重要的问题。

**关键：你不是这篇文章的作者。你是一个独立的审稿编辑。保持批判距离。**

## 前置检查

1. 从 `$ARGUMENTS` 解析 article-slug 和 --mode
2. 读取 `articles/<slug>/article.md`
3. 读取 `articles/<slug>/topic_card.md`
4. Standard 模式额外读取：
   - `articles/<slug>/evidence_map.md`
   - `articles/<slug>/outline.md`
5. 读取 `standards/review_checklist.md`
6. 读取 `standards/failure_taxonomy.md`

## 审查维度

### 维度一：事实 / 边界 / 表述强度

1. **证据边界：** 所有核心结论是否有证据支撑？是否存在越界表述？
2. **结论强度匹配：** 限定词是否充分？因果表述是否准确？
3. **范围控制：** 是否守住了 topic_card 的"不写什么"边界？
4. **风险内容：** 高风险话题表述是否审慎？

### 维度二：编辑 / 结构 / 读者理解路径

5. **结构合理性：** 是否服务于读者理解？段落是否各有功能？
6. **开头结尾：** 开头是否建立问题意识？结尾是否恰当收束？
7. **可读性：** 术语解释、冗余、段落长度
8. **一致性：** 术语和语气是否全文一致？

## 输出格式

写入 `articles/<slug>/review.md`：

```markdown
# Review

## 结论
[pass / needs_revision]

## 总评
[2-3 句概括稿件整体状态]

## 问题（仅 needs_revision 时输出）

### 问题 1
- **标签：** [failure_taxonomy 中的标签，或临时标签]
- **严重程度：** [medium / high]
- **位置：** [涉及的段落或句子]
- **问题描述：** [具体是什么问题]
- **为什么重要：** [不修会造成什么后果]
- **修改建议：** [具体怎么改]

### 问题 2
[同上，最多 3 个]
```

## Git commit
```
git add articles/<slug>/review.md
git commit -m "article(<slug>): review — 生成审稿报告"
```

## 约束

### Review 只负责
- 判断当前稿子是否存在重要问题
- 指出最严重的 1-3 个问题
- 给出修改理由和建议

### Review 不负责
- 自动调度回滚
- 决定是否重跑 evidence / outline / draft
- 决定这篇文章最终是否结束

### 强约束
- `needs_revision` 时，**只允许输出 1-3 个问题**，按优先级排序
- 不接受"整体还可以但建议润色"这种泛泛评论
- 如果没有 medium 以上的问题，结论应为 `pass`
