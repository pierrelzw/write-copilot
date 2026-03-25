# 失败模式标签词典（Failure Taxonomy）

本文件是系统级问题标签词典，用于规范 review 标签、帮助 retrospective 统计高频失败模式。

---

## 证据类

### `evidence-overreach`
将证据强度不足的结论写成了确定性表述。

### `evidence-gap`
文中出现了 evidence_map 中没有覆盖的新论断。

### `causation-conflation`
将相关性表述为因果关系。

### `missing-qualifier`
缺少必要的限定词（如"部分"、"在特定条件下"、"初步"等）。

---

## 范围类

### `scope-creep`
文章内容超出了 topic_card 定义的写作范围。

### `completeness-padding`
为了让文章显得"完整"而填充了无实质证据支撑的内容。

---

## 表达类

### `style-overrides-substance`
为了模仿文风而牺牲了表述准确性。

### `false-confidence`
语气传递出超过证据支撑的确定性。

### `hedging-erosion`
在改写过程中，原本有的限定词被削弱或删除。

---

## 结构类

### `structure-disconnect`
段落或章节之间缺乏逻辑关联，读者难以跟随。

### `orphan-section`
某个章节与文章核心问题没有回扣关系。

---

## 更新规则

- 此文件不随手增长
- review 可先用临时标签记录
- retrospective 汇总后提出更新建议
- 由用户决定是否采纳新标签
