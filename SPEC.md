````markdown
# Claude Code 科普写作系统开发 Spec（MVP）

## 1. 目标

构建一个基于 Claude Code 的科普文章写作系统。  
目标不是“直接生成一篇像样文章”，而是让系统按接近专业科普编辑流程的方式工作：

- 先明确任务边界，再组织证据，再搭建结构，再写成初稿
- 将“判断”和“表达”拆开，降低模型为了流畅成稿而越过证据边界的风险
- 为每一步产出明确中间文件，便于检查、迭代、复盘
- 通过 review 把关质量，通过 retrospective 反推前序 skill 和规则的优化方向
- 尽量减少人工维护文章级文件和流程状态的负担

---

## 2. 核心原则

### 2.1 流程原则

- 流程先于文风
- 判断先于表达
- 证据先于观点

### 2.2 工程原则

- 先跑通主循环，再增加复杂度
- 中间产物必须可检查
- 文件结构服务于写作质量，不为流程而流程
- MVP 不引入正式回滚状态机
- MVP 不引入发布层文件
- MVP 不增加“批准建议记录”文件

### 2.3 质量原则

系统必须尽量避免以下失真：

- 把初步发现写成确定结论
- 为了文章完整感而扩大发挥
- 为了表达顺滑而弱化限定词
- 为了模仿文风而突破证据边界

---

## 3. MVP 总体架构

MVP 采用统一 skill + 模式控制的方式，而不是为轻量模式和标准模式分别维护完整的两套 skill。

### 3.1 设计决策

不采用：

- `/brief` + `/brief-lite`
- `/draft` + `/draft-lite`
- `/review` + `/review-lite`

优先采用：

- `/brief`
- `/research`
- `/outline`
- `/draft`
- `/rewrite-with-style`
- `/review`
- `/retrospective`

其中部分 skill 支持 mode：

- `mode = auto | standard | lite`

### 3.2 为什么这样设计

这样做的原因：

1. 避免 skill 数量过多，降低维护成本
2. 让轻量模式与标准模式共用同一套核心规则
3. 方便 retrospective 归因，不会因为 skill 分裂而模糊问题来源
4. 后续如果某个 lite 流程稳定成为高频独立动作，再考虑拆 skill

---

## 4. 模式设计

系统支持两种文章流程模式：

- `standard`
- `lite`

并支持一个默认判断入口：

- `auto`

### 4.1 mode 的含义

#### `standard`
适用于中长稿、风险较高话题、争议较强话题、证据边界要求高的话题。

#### `lite`
适用于短稿、低风险、低争议、结构简单的话题。  
轻量模式不是少做判断，而是把部分判断内化到 skill 内部，减少显式中间文件。

#### `auto`
由 skill 根据当前话题和上下文建议采用 `standard` 或 `lite`。  
如果判断不明确，默认偏向 `standard`。

### 4.2 mode 判断规则（MVP）

满足任一项，优先采用 `standard`：

- 预计正文较长（建议阈值：约 1500 字以上）
- 涉及医学、健康、营养、心理、儿童、安全等高风险领域
- 涉及高争议议题
- 涉及较强因果判断或机制解释
- 涉及热点事件，需要严格控制证据边界
- 任务边界本身尚不稳定，需先明确“这篇到底要写什么、不写什么”

否则可采用 `lite`。

### 4.3 mode 的使用方式

skill 应支持以下调用方式：

- 显式指定：`/brief --mode standard`
- 显式指定：`/brief --mode lite`
- 默认自动：`/brief --mode auto`

推荐默认入口为 `auto`。  
但在高风险场景下，系统应保守，优先落入 `standard`。

---

## 5. 文件体系

## 5.1 文章级文件（standard）

- `topic_card.md`
- `evidence_map.md`
- `outline.md`
- `article_raw.md`
- `article.md`
- `review.md`

## 5.2 文章级文件（lite）

- `topic_card.md`
- `article_raw.md`
- `article.md`
- `review.md`

说明：

- 轻量模式下不强制单独落盘 `evidence_map.md`、`outline.md`
- 这些判断和组织动作仍应在 skill 内部完成，只是不作为显式中间文件保留

## 5.3 系统级文件

- `CLAUDE.md`
- `standards/evidence_rubric.md`
- `standards/review_checklist.md`
- `standards/failure_taxonomy.md`
- `style/voice_profile.md`（由 `/learn-style` 生成，gitignored）
- `style/rewrite_pairs.md`（由 `/learn-style` 生成，gitignored）

## 5.4 当前不需要的文件

MVP 暂不引入：

- `input.md`
- `publish.md`
- `approval.md`
- 正式状态文件
- 回滚请求文件

---

## 6. 目录结构建议

```text
project-root/
├─ CLAUDE.md
├─ standards/
│  ├─ evidence_rubric.md
│  ├─ review_checklist.md
│  └─ failure_taxonomy.md
├─ style/
│  ├─ voice_profile.example.md   # 模板
│  ├─ voice_profile.md           # 用户实际画像（gitignored）
│  ├─ rewrite_pairs.example.md   # 模板
│  └─ rewrite_pairs.md           # 用户实际示例对（gitignored）
├─ articles/
│  └─ <article-slug>/
│     ├─ topic_card.md
│     ├─ evidence_map.md        # standard 模式下生成
│     ├─ outline.md             # standard 模式下生成
│     ├─ article_raw.md         # standard 模式下生成
│     ├─ article.md
│     └─ review.md
└─ retrospectives/
   └─ YYYY-MM-DD_<batch-or-topic>.md
````

---

## 7. 技能职责与输入输出契约

## 7.1 `/brief`

### 目标

明确文章任务定义，形成 `topic_card.md`。

### 输入

* 用户提出的话题、意图、需求说明
* 可选：已有背景材料、目标读者说明、长度要求、风格要求

### 输出

* `topic_card.md`

### 行为要求

1. 分析用户输入，提出 2-3 个差异化的选题角度（proposals）供用户选择或调整
2. 根据用户选择，通过澄清问题逐步收敛任务边界（核心问题范围、排除边界、风险点）
3. 信息充分后，生成 `topic_card` 建议版本
4. 在得到确认后再写入 `topic_card.md`

### `topic_card.md` 最低应包含

* 文章题目或工作标题
* 文章目标
* 目标读者
* 核心问题
* 不写什么
* 风险点/敏感点
* 推荐 mode（standard / lite）
* mode 判断理由

### mode 行为

* `standard`：输出完整 `topic_card.md`
* `lite`：仍输出 `topic_card.md`，但允许更简洁
* `auto`：先判断推荐模式，再按对应模式工作

---

## 7.2 `/research`

### 目标

通过联网调研和来源核查，建立可信的事实框架，输出 `evidence_map.md`。

### 输入

* `topic_card.md`
* `evidence_rubric.md`（分级标准、来源可信度层级、强度判定规则）

### 输出

* `evidence_map.md`

### 仅在以下情况下运行

* `mode = standard`
* 或者用户明确要求显式输出 evidence_map 文件

### 核心流程

1. **Claim Inventory** — 从核心问题拆解为具体声明，编号、标注风险级别和搜索优先级
2. **调研与初筛** — WebSearch 联网搜索，建立事实框架，用调研表整理来源
3. **深核查 + 分级** — 对高风险和拟进入正文的结论做严格核查，按 rubric 分级
4. **标注写作边界** — 可写强度（可落地句式）、越界表述清单（三列：越界表述/原因/替代）
5. **陷阱自检** — 统计操纵、脱离语境、虚假对等、幸存者偏差、因果混淆

### 执行约束

* 先列声明再搜索，禁止发散搜索
* 每个核心问题最多 3 轮搜索
* 以"足以支撑可写强度"为停止标准
* 搜不到 ≠ 不成立

### `evidence_map.md` 建议结构

* 搜索与验证摘要
* 调研表（信息点、来源、来源类型、可信度梯队、是否进入正文、备注）
* 核心问题与证据（含强度等级、时效标注、可写强度、关键来源、陷阱检查）
* 越界表述清单（越界表述、原因、替代表述）
* 证据缺口
* 仍待确认的问题

---

## 7.3 `/outline`

### 目标

把任务定义和证据结构组织成文章提纲，输出 `outline.md`。

### 输入

* `topic_card.md`
* `evidence_map.md`

### 输出

* `outline.md`

### 仅在以下情况下运行

* `mode = standard`
* 或用户明确要求显式提纲文件

### 核心要求

* 每一部分有明确功能
* 每段围绕一个中心句或中心任务
* 结构能够回扣 topic 和 evidence
* 不为了“完整性”引入无证据支撑的新分支

### `outline.md` 建议结构

* 开头要解决什么问题
* 主体分几部分
* 每部分中心句
* 每部分对应证据点
* 结尾如何收束

---

## 7.4 `/draft`

### 目标

生成内容骨架成立的初稿。

### 输入（standard）

* `topic_card.md`
* `evidence_map.md`
* `outline.md`

### 输出（standard）

* `article_raw.md`

### 输入（lite）

* `topic_card.md`
* skill 内部完成 evidence/outline 的隐式整理

### 输出（lite）

* `article_raw.md`

### 核心要求

* 只负责内容整合，不负责仿写用户风格
* 保持论证成立
* 保持表述强度与证据强度匹配
* 对不确定内容使用合适限定

---

## 7.5 `/rewrite-with-style`

### 目标

在不突破证据边界的前提下，将稿件改写成更接近用户风格的版本。

### 输入

* `article_raw.md`
* `style/voice_profile.md`
* `style/rewrite_pairs.md`

### 输出

* `article.md`

### 核心要求

* 只能优化表达，不能新增未经支撑的重要判断
* 不能抬高结论强度
* 不能为了“像作者”而制造额外因果、额外确定性、额外立场
* 不能擅自扩展文章范围

---

## 7.6 `/review`

### 目标

根据既定原则审查当前稿件，只指出当前最重要的问题。

### 输入

* `article.md`
* `topic_card.md`
* standard 下可附加：

  * `evidence_map.md`
  * `outline.md`
* `standards/review_checklist.md`
* `standards/failure_taxonomy.md`

### 输出

* `review.md`

### 结论类型

只保留两种：

* `pass`
* `needs_revision`

### review 职责边界

review 不负责：

* 自动调度回滚
* 决定是否重跑 research / outline / draft
* 决定这篇文章最终是否结束

review 只负责：

* 判断当前稿子是否存在重要问题
* 指出最严重的 1–3 个问题
* 给出修改理由和建议

### review 视角

应同时覆盖两个维度：

1. 事实 / 边界 / 表述强度
2. 编辑 / 结构 / 读者理解路径

### 强约束

`needs_revision` 时，只允许输出 1–3 个“当前最值得修的问题”，按优先级排序。

### `review.md` 建议结构

* 结论：`pass` / `needs_revision`
* 总评
* Top 1–3 问题

  * 标签
  * 严重程度（medium / high）
  * 问题描述
  * 为什么重要
  * 修改建议

---

## 7.7 `/retrospective`

### 目标

不是生产文章，而是优化系统。

### 输入

* 初版稿（通常为 `article_raw.md` 或首版 `article.md`）
* 最终版 `article.md`
* `review.md`
* 必要时参考 `topic_card.md`、`evidence_map.md`、`outline.md`

### 输出

* 一份 retrospective 文档，建议存入 `retrospectives/`

### 核心问题

至少回答以下四个问题：

1. 初版最关键的缺陷是什么？
2. review 抓到了什么，漏掉了什么？
3. 这些漏掉的问题，最早应该在哪一步被发现或避免？
4. 应优化哪个 skill、哪条规则、哪个 taxonomy 标签？

### 输出要求

必须落到可执行建议，不接受泛泛总结。

正确示例方向：

* `/outline` 规则需要要求每个部分回扣主问题
* `review_checklist.md` 需要新增“结论强度是否高于 evidence_map 标注强度”
* `failure_taxonomy.md` 需要新增某类标签
* `/rewrite-with-style` 需要新增“不得引入新的因果连接”规则

---

## 8. Session 编排方案

MVP 采用你当前倾向的 session 方案：

### 8.1 Session A：内容主链串行生成

在同一个 session 中自动串行完成：

1. `topic_card.md`
2. `evidence_map.md`（standard）
3. `outline.md`（standard）
4. `article_raw.md`（standard）

或在 lite 模式下完成：

1. `topic_card.md`
2. 内部 evidence/outline 判断
3. `article_raw.md`

### 8.2 Session B：风格改写

新开一个 session，专门执行：

* `/rewrite-with-style`
* 产出 `article.md`

这样做的原因：

* 将内容整合与风格表达进一步隔离
* 降低前序上下文对风格重写的干扰
* 让 rewrite 更聚焦于表达层任务

### 8.3 Session C：审稿

再开一个独立 session，专门执行：

* `/review`
* 产出 `review.md`

这样做的原因：

* 避免 review 继承生成链条中的“作者惯性”
* 让审稿视角更独立
* 更接近真实编辑流程中的“另一个审稿脑”

### 8.4 人工修改

review 完成后：

* 不增加批准记录文件
* 由你直接查看 `review.md`
* 你自行决定是否修改、如何修改
* 修改直接发生在 `article.md`
* 用 Git 记录过程

---

## 9. `CLAUDE.md` 的定位

MVP 阶段不再使用“workflow-manager”这一术语。
统一改为更具体的说法：

* `CLAUDE.md` 中的流程编排规则
* 顶层命令如何串联各 skill
* 文件生成与更新规则
* Git 自动提交规则

### 9.1 `CLAUDE.md` 负责什么

* 定义文章目录结构
* 定义每个 skill 的职责和调用顺序
* 定义 mode 判断规则
* 定义 standard / lite 的文件生成策略
* 定义 session 拆分策略
* 定义 review 后的人机分工
* 定义 retrospective 的触发方式
* 定义 Git 自动提交规则

### 9.2 `CLAUDE.md` 不负责什么

* 不承担复杂状态机
* 不承担正式回滚逻辑
* 不承担发布层适配逻辑

---

## 10. Git 与自动提交规则

## 10.1 核心原则

MVP 阶段采用：

**每个关键产物首次生成即 commit。**

### standard 模式下建议 commit 点

* `topic_card.md`
* `evidence_map.md`
* `outline.md`
* `article_raw.md`
* `article.md`
* `review.md`

### lite 模式下建议 commit 点

* `topic_card.md`
* `article_raw.md`
* `article.md`
* `review.md`

## 10.2 修改后的处理

* 文件修改后允许自动 commit
* 但不自动触发下游 skill 覆盖重跑
* 可以在提示中说明哪些下游产物可能失效

例如：

* `topic_card.md` 修改后，提醒 `evidence_map.md`、`outline.md`、`article_raw.md`、`article.md`、`review.md` 可能受影响
* `article.md` 修改后，提醒 `review.md` 可能已过时

---

## 11. review 后的人机分工

## 11.1 AI 负责

* 生成稿件
* 进行审稿
* 输出 `review.md`
* 在你要求时协助改稿

## 11.2 你负责

* 决定是否接受 review 提示
* 决定如何改
* 决定何时结束这篇稿
* 决定是否触发 retrospective
* 决定是否采纳系统级优化建议

## 11.3 当前不做的事

MVP 暂不做：

* review 建议批准记录文件
* 自动批准 / 自动驳回机制
* 审后自动修订链路

---

## 12. failure taxonomy

## 12.1 作用

`standards/failure_taxonomy.md` 是系统级问题标签词典，用于：

* 规范 review 标签
* 帮 retrospective 统计高频失败模式
* 追踪哪些问题在重复出现

它不是随手增长的问题清单。

## 12.2 更新来源

以下情况可触发更新建议：

1. review 反复出现、现有 taxonomy 难以准确描述的问题
2. 你多次人工指出的同类问题
3. 系统规则升级后开始识别出的新问题类型

## 12.3 更新流程

* review 先用临时标签记录
* retrospective 汇总
* 由系统提出更新建议
* 由你决定是否采纳

---

## 13. retrospective 触发节奏

MVP 建议：

* 默认每 3 篇文章做一次 retrospective
* 如果连续出现同类失败，可提前触发

不要求每篇文章结束都立即做 retrospective。

---

## 14. 需要统一修正的表述

本 spec 中应统一避免使用容易引发误解的术语：

### 不建议继续使用

* workflow-manager

### 建议替换为

* `CLAUDE.md` 中的流程编排规则
* 顶层命令编排逻辑
* Claude Code 项目内的流程控制规则

如果历史文档中已有 “workflow-manager”，应统一替换，避免误以为这是 Claude Code 的内置对象。

---

## 15. MVP 主链定义

## 15.1 Standard 主链

1. `/brief --mode standard|auto`
2. `/research`
3. `/outline`
4. `/draft`
5. `/rewrite-with-style`
6. `/review`
7. 你人工修改 `article.md` 并最终拍板
8. 必要时 `/retrospective`

## 15.2 Lite 主链

1. `/brief --mode lite|auto`
2. `/draft --mode lite`
3. `/rewrite-with-style`
4. `/review --mode lite`
5. 你人工修改 `article.md` 并最终拍板
6. 必要时 `/retrospective`

---

## 16. 实现优先级

## 16.1 第一优先级

先实现：

* 目录结构
* `CLAUDE.md`
* `/brief`
* `/research`
* `/outline`
* `/draft`
* `/rewrite-with-style`
* `/review`
* Git 自动提交
* Session A/B/C 的基本编排规则

## 16.2 第二优先级

再实现：

* `/retrospective`
* `failure_taxonomy.md` 更新建议机制
* 更细的 mode 自动判断规则
* 失效文件提示机制

## 16.3 暂缓实现

暂缓：

* `/revise`
* `publish.md`
* 发布层 skill
* 封面图/插图联动逻辑
* 自动回滚状态机
* review 后自动重跑链路
* 批准记录文件

---

## 17. 最终验收标准

MVP 是否成功，不看“能不能自动写完”，而看以下几点：

1. 是否能稳定跑通：

   * brief → research → outline → draft → rewrite → review

2. review 是否真的能抓住最重要的问题，而不是泛泛评论

3. 你在 review 后的人工修改是否明显少于原先的纯手工 AI 写稿流程

4. retrospective 是否能提出明确、可执行的 skill/规则优化建议

5. 这套系统是否足够轻，能被持续使用，而不是因为流程过重被放弃

---

## 18. 一句话总结

这是一个“先把事实和结构站稳，再让风格来表达”的科普写作系统。
MVP 的关键不是把所有能力一次做全，而是先用统一 skill + mode 控制 + 明确中间文件 + 独立 review session，把最小质量闭环跑起来。

```
```

