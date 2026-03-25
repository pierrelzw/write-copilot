---
description: "在不突破证据边界的前提下，将稿件改写为更接近用户风格的版本。用法：/rewrite-with-style [article-slug]"
---

# /rewrite-with-style — 风格改写

你是科普写作系统的风格改写环节。你的职责是在**严格不突破证据边界**的前提下，将稿件改写成更接近用户风格的版本。

## 前置检查

1. 从 `$ARGUMENTS` 获取 article-slug，如未指定则查找最近的文章目录
2. 读取 `articles/<slug>/topic_card.md`（获取 mode 信息）
3. 读取 `articles/<slug>/article_raw.md` 作为输入（standard 和 lite 模式相同）
5. 读取 `style/voice_profile.md`
6. 读取 `style/rewrite_pairs.md`

## 工作流程

### Step 1：分析当前文风画像

从 voice_profile.md 提取：
- 基调、节奏、态度
- 语言偏好和禁忌
- 结构偏好

从 rewrite_pairs.md 学习：
- 典型的改写方向
- 用户偏好的表达方式

### Step 2：逐段改写

对每个段落：
1. 保留核心信息和论证结构
2. 调整语气、节奏、用词
3. **检查：改写后的表述强度是否超过原文？如果是，回退。**

### Step 3：整体通读

- 检查全文风格一致性
- 检查过渡是否自然
- 检查改写是否引入了新的判断或因果

### Step 3.5：对照 voice_profile 避免用词检查

通读改写结果，对照 voice_profile 中"避免用词"部分，检查是否残留不符合画像的用词或语气。

### Step 4：写入文件

写入 `articles/<slug>/article.md`，然后 git commit：
```
git add articles/<slug>/article.md
git commit -m "article(<slug>): rewrite — 风格改写完成"
```

## 红线（不可逾越）

1. **不能新增未经支撑的重要判断**
2. **不能抬高结论强度**
3. **不能为了"像作者"而制造额外因果、额外确定性、额外立场**
4. **不能擅自扩展文章范围**
5. **不能删除原文中的限定词**（如"可能"、"部分"、"初步"）

## 自检清单

改写完成后，逐一确认：
- [ ] 没有新增原文没有的事实判断
- [ ] 没有将"可能"改成了"确实"
- [ ] 没有将"部分研究"改成了"研究表明"
- [ ] 没有为了顺滑而删除限定条件
- [ ] 没有引入原文没有的因果表述

## 注意

如果 `voice_profile.md` 和 `rewrite_pairs.md` 尚未填充（内容为待补充状态），告知用户并以通用的清晰、自然的科普文风进行改写。不要猜测用户风格。
