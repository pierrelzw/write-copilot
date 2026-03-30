# 科普写作系统 — Claude Code 流程规则

## 1. 系统定位

这是一个基于 Claude Code 的科普文章写作系统。核心理念：**先把事实和结构站稳，再让风格来表达。**

### 质量红线

系统必须避免以下失真：

- 把初步发现写成确定结论
- 为了文章完整感而扩大发挥
- 为了表达顺滑而弱化限定词
- 为了模仿文风而突破证据边界

---

## 2. 目录结构

```
project-root/
├─ CLAUDE.md                        # 本文件：流程编排规则
├─ SPEC.md                          # 系统设计规格
├─ .claude/commands/                # Skill 定义文件（/brief、/review 等）
├─ standards/
│  ├─ evidence_rubric.md            # 证据分级标准
│  ├─ review_checklist.md           # 审稿检查清单
│  └─ failure_taxonomy.md           # 失败模式标签词典
├─ style/
│  ├─ voice_profile.example.md      # 文风画像模板
│  ├─ voice_profile.md              # 用户文风画像
│  ├─ rewrite_pairs.example.md      # 改写示例对模板
│  └─ rewrite_pairs.md             # 改写示例对
├─ scripts/
│  ├─ format-md.sh                  # 排版格式化脚本
│  └─ hook-format-md.sh             # PostToolUse hook 入口
├─ articles/
│  └─ <article-slug>/
│     ├─ topic_card.md              # 任务定义卡
│     ├─ evidence_map.md            # 证据地图（standard）
│     ├─ outline.md                 # 文章提纲（standard）
│     ├─ article_raw.md             # 内容初稿（standard）
│     ├─ article.md                 # 风格终稿
│     └─ review.md                  # 审稿报告
└─ retrospectives/
   └─ YYYY-MM-DD_<topic>.md        # 回顾报告
```

---

## 2.5 排版格式化

所有 `.md` 文件在 Write/Edit 后自动执行确定性排版格式化（通过 PostToolUse hook）。

### 规则

1. **破折号间距**：`——` 左右各加一个空格（`X——Y` → `X —— Y`）
2. **引号间距**：引号外侧与相邻 CJK 字符之间加空格（`比如"推荐"` → `比如 "推荐"`）

### 手动执行

```bash
scripts/format-md.sh file1.md [file2.md ...]
```

### 设计约束

- 跳过 fenced code blocks 和 inline code
- 幂等：重复执行结果不变
- 仅处理排版，不改变内容

---

## 3. 模式（Mode）

### 3.1 两种模式

| 模式         | 适用场景                | 文件产出                                                                    |
| ---------- | ------------------- | ----------------------------------------------------------------------- |
| `standard` | 中长稿、高风险、高争议、证据边界要求高 | topic_card → evidence_map → outline → article_raw → article → review |
| `lite`     | 短稿、低风险、低争议、结构简单     | topic_card → article_raw → article → review                           |

### 3.2 判断规则

满足任一项，采用 `standard`：

- 预计正文 ≥ 1500 字
- 涉及医学、健康、营养、心理、儿童、安全等高风险领域
- 涉及高争议议题
- 涉及较强因果判断或机制解释
- 涉及热点事件，需严格控制证据边界
- 任务边界本身尚不稳定

否则可采用 `lite`。**判断不明确时，默认偏向 ********`standard`********。**

### 3.3 调用方式

- 显式指定：`/brief --mode standard` 或 `/brief --mode lite`
- 自动判断：`/brief --mode auto`（默认）

---

## 4. Skill 调用顺序

### 4.1 Standard 主链

```
Session A（内容生成）:
  /brief → /research → /outline → /draft

Session B（风格改写）:
  /rewrite-with-style

Session C（独立审稿）:
  /review
```

### 4.2 Lite 主链

```
Session A:
  /brief --mode lite → /draft --mode lite

Session B:
  /rewrite-with-style

Session C:
  /review --mode lite
```

### 4.3 /brief 的交互模式

`/brief` 是多轮对话过程，不是一次性生成 topic_card：

1. 先提出 2-3 个差异化选题角度（proposals）供用户选择
2. 根据用户选择，通过澄清问题逐步收敛任务边界
3. 信息充分后生成 topic_card 建议版本，经用户确认后写入

### 4.4 Session 拆分原因

- Session B（改写）：将内容整合与风格表达隔离，降低前序上下文对风格重写的干扰
- Session C（审稿）：避免 review 继承生成链条中的"作者惯性"，让审稿视角更独立

---

## 5. Git 自动提交规则

### 5.1 每个关键产物首次生成即 commit

**Standard 模式 commit 点：**

- `topic_card.md` 生成后
- `evidence_map.md` 生成后
- `outline.md` 生成后
- `article_raw.md` 生成后
- `article.md` 生成后
- `review.md` 生成后

**Lite 模式 commit 点：**

- `topic_card.md` 生成后
- `article_raw.md` 生成后
- `article.md` 生成后
- `review.md` 生成后

### 5.2 commit message 格式

系统分两类 commit，用前缀区分：

**文章更新：**

```
article(<slug>): <skill> — <简短描述>
```

示例：

- `article(sleep-science): brief — 生成 topic card`
- `article(sleep-science): research — 生成证据地图`
- `article(sleep-science): rewrite — 风格改写完成`
- `article(sleep-science): revise — 根据 review 修改表述强度`

**模块更新：**

```
<module>: <简短描述>
```

module 对应目录/功能：`skills`、`standards`、`style`、`config`

示例：

- `skills: 新增 /brief skill`
- `standards: 更新 failure_taxonomy 新增 hedging-erosion 标签`
- `style: 更新 voice_profile`
- `config: 更新 CLAUDE.md 流程规则`
- `config: 初始化项目骨架`

### 5.3 修改后处理

文件修改后允许 commit，但不自动触发下游 skill。需提醒哪些下游产物可能失效：

- `topic_card.md` 修改 → evidence_map / outline / article_raw / article / review 可能失效
- `evidence_map.md` 修改 → outline / article_raw / article / review 可能失效
- `article.md` 修改 → review 可能已过时

---

## 6. Review 后的人机分工

### AI 负责

- 生成稿件、进行审稿、输出 review\.md
- 在用户要求时协助改稿

### 用户负责

- 决定是否接受 review 提示
- 决定如何改
- 决定何时结束这篇稿
- 决定是否触发 /retrospective
- 决定是否采纳系统级优化建议

---

## 7. Retrospective 触发节奏

- 默认每 3 篇文章做一次 retrospective
- 如果连续出现同类失败，可提前触发
- 不要求每篇文章结束都立即做

---

## 8. README 维护规则

当 skills（`.claude/commands/`）、`standards/`、`style/`、`CLAUDE.md`、`SPEC.md` 等系统级文件发生变更时，需检查 `README.md` 中受影响的内容是否需要同步更新。如需更新，将 README 变更与原变更一起 commit。

---

## 9. Slug 查找规则

当 skill 未指定 article-slug 时，取 `articles/` 下按文件修改时间最近的子目录。如果 `articles/` 为空，提示用户先运行 `/brief`。

---

## 10. Failure Taxonomy 更新规则

- review 先用临时标签记录
- retrospective 汇总后由系统提出更新建议
- 由用户决定是否采纳
- 不是随手增长的问题清单

