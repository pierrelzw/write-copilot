# Claude Code 快捷键指南：新手必知的高效操作

刚装好 Claude Code，输入问题、等回答、再输入——这样当然能用，但总觉得哪里不太顺手。比如想换个行却直接发送了，想打断它却不知道按什么，眼看上下文快满了也不知道怎么处理。

这篇就是帮你解决这些问题的。按实际使用场景，把最值得记住的快捷键和命令过一遍。

## 输入与编辑

**换行：Option+Enter（Mac）/ Alt+Enter**

Claude Code 默认回车就是发送。想打个多行提示词，按 Option+Enter 插入换行。如果你的终端不支持，`\` + Enter 是通用方案。

**在编辑器里写长提示词：Ctrl+G**

提示词超过三五行，在命令行里编辑就很痛苦了。Ctrl+G 会打开你的默认编辑器（比如 VS Code 或 Vim），写完保存退出，内容自动填回输入框。适合写复杂的多步指令。

**粘贴图片：Ctrl+V**

截图或复制一张图片后，直接 Ctrl+V 粘贴到 Claude Code 的输入框里。不用先存成文件再用路径引用。

## 控制 Claude 的行为

**打断回答：Ctrl+C**

Claude 答到一半发现方向不对？Ctrl+C 立刻打断。已经输出的内容会保留在对话里，你可以接着调整指令。

**撤回上一步：Esc Esc（连按两次）**

比 Ctrl+C 更进一步——不只是打断，而是把上一轮对话直接撤回。Claude 修改了文件但改错了？Esc Esc 可以恢复代码到修改前的状态。

**切换模型：Option+P（Mac）/ Alt+P**

对话中途想换个模型（比如从 Sonnet 切到 Opus），不用退出重来。Option+P 直接弹出模型选择，切换后当前对话继续。

**切换快速模式：Option+O（Mac）/ Alt+O**

快速模式让输出速度更快，适合简单任务。Option+O 一键切换开关。

**切换深度思考：Option+T（Mac）/ Alt+T**

遇到复杂问题想让 Claude 想得更深？Option+T 开启 extended thinking 模式。

**切换权限模式：Shift+Tab**

Claude Code 每次执行文件操作都要你确认，觉得烦？Shift+Tab 在不同权限模式之间切换。想放手让它干活就切到更宽松的模式，想严格把关就切回来。

## 上下文管理

**压缩对话：/compact**

对话太长，上下文快满了。输入 `/compact` 让 Claude 把之前的对话压缩成摘要，释放空间继续工作。你还可以加一句提示告诉它压缩时重点保留什么，比如 `/compact 保留所有关于数据库改动的内容`。

**清空重来：/clear**

想彻底开始一段新对话，输入 `/clear`。之前的上下文全部清除，但文件改动不受影响。

## 实用命令

**查看花费：/cost**

想知道这次对话用了多少 token、花了多少钱？`/cost` 直接看。

**复制回答：/copy**

想把 Claude 最后一次回答复制到剪贴板，不用手动选中，`/copy` 搞定。想复制倒数第 N 次回答可以 `/copy N`。

**引用文件：@**

输入 `@` 后跟文件路径，会触发自动补全。比起手动打完整路径，这个方式更快也不容易出错。

**直接跑命令：!**

想跑个 shell 命令又不想离开 Claude Code？输入 `! git status` 或 `! npm test`，命令输出会直接进入对话上下文，Claude 可以看到结果并据此继续工作。

**查看上下文用量：/context**

不确定上下文还剩多少空间？`/context` 用一个彩色方格图展示当前的上下文占用情况，一目了然。

## Mac 用户注意

如果你发现 Option 组合键不生效，需要在终端里配置一下：

- **iTerm2**：Settings → Profiles → Keys → 把 Left Option Key 设为 "Esc+"
- **Terminal.app**：Settings → Profiles → Keyboard → 勾选 "Use Option as Meta Key"
- **VS Code 终端**：搜索设置 `terminal.integrated.macOptionIsMeta`，设为 true

配置完重启终端就好了。

## 速查表

| 快捷键 | 功能 |
|--------|------|
| Enter | 发送消息 |
| Option+Enter | 换行 |
| Ctrl+C | 打断回答 |
| Esc Esc | 撤回上一步 |
| Ctrl+G | 用编辑器写提示词 |
| Ctrl+V | 粘贴图片 |
| Option+P | 切换模型 |
| Option+O | 切换快速模式 |
| Option+T | 切换深度思考 |
| Shift+Tab | 切换权限模式 |

| 命令 | 功能 |
|------|------|
| /compact | 压缩对话释放上下文 |
| /clear | 清空对话重来 |
| /cost | 查看 token 用量 |
| /copy | 复制最后一次回答 |
| /context | 查看上下文占用 |
| @ | 引用文件（自动补全） |
| ! 命令 | 在对话中跑 shell 命令 |

快捷键信息基于 2026 年 3 月的版本，后续版本可能有变化。遇到不确定的，随时输入 `/help` 查看最新的完整列表。
