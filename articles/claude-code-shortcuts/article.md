# Claude Code 快捷键指南：新手必知的高效操作

> 按场景整理 Claude Code 最值得记住的快捷键和命令

刚开始用 Claude Code 的时候，我就是傻乎乎地打字、回车、等回答、再打字。能用是能用，但老觉得哪里不对劲 —— 想换个行，结果直接发出去了；想打断它，不知道按什么；眼看上下文快满了，干着急。

后来陆续发现了一些快捷键，每次都是"早知道就好了"的感觉。整理一下，省得你也走弯路。

## 1. **输入与编辑**

**Option/Alt+Enter —— 换行**

Claude Code 默认回车就是发送。想写个多行的提示词，按 Option+Enter（Mac）或 Alt+Enter（Linux/Windows）插入换行。终端不支持的话，`\` + Enter 是通用方案。

> 下文中 Option 系列快捷键，Linux/Windows 上对应的都是 Alt 键。

**Ctrl+G —— 打开编辑器写长提示词**

提示词超过三五行，在命令行里改来改去就很痛苦了。Ctrl+G 会弹出默认编辑器（VS Code、Vim 都行），写完保存退出，内容自动填回输入框。写复杂的多步指令时特别好用。

**Ctrl+V —— 粘贴图片**

截图或复制一张图片后，直接 Ctrl+V 粘贴。不用先存成文件再引用路径。

## 2. **控制 Claude 的行为**

这组快捷键我用得最多。

**Ctrl+C —— 打断回答**

Claude 答到一半，发现方向不对？Ctrl+C 立刻打断。已经输出的内容会保留在对话里，接着调整指令就行。

**Esc Esc（连按两次）—— 撤回上一步**

比 Ctrl+C 更狠 —— 不只是打断，而是把上一轮对话直接撤回。Claude 改了文件但改错了？Esc Esc 可以恢复到修改前的状态。

**Option+P —— 切换模型**

对话中途想换个模型（比如从 Sonnet 切到 Opus），不用退出重来。Option+P 弹出模型选择，切完当前对话继续。

**Option+O —— 切换快速模式**

快速模式输出更快，适合简单任务。一键开关。

**Option+T —— 切换深度思考**

遇到复杂问题，开一下 extended thinking，让 Claude 想得更深。

**Shift+Tab —— 切换权限模式**

Claude Code 每次改文件都要确认，觉得烦？Shift+Tab 在不同权限模式之间切换。想放手让它干活就切宽松点，想严格把关就切回来。

## 3. **上下文管理**

对话长了之后，上下文会越来越满，Claude 的表现也会开始下降。这两个命令很实用：

- `/compact` —— 把之前的对话压缩成摘要，释放空间继续工作。还可以加一句提示，比如 `/compact 保留所有关于数据库改动的内容`
- `/clear` —— 彻底清空对话，重新开始。文件改动不受影响

## 4. **实用命令**

这几个命令不算快捷键，但真的好用：

- `/cost` —— 看这次对话用了多少 token
- `/copy` —— 把 Claude 最后一次回答复制到剪贴板，不用手动选中。`/copy 2` 复制倒数第二次
- `/context` —— 用彩色方格图展示上下文占用情况，一目了然
- `@` —— 输入 `@` 后跟文件路径，会触发自动补全。比手打路径快，也不容易打错
- `! 命令` —— 想跑个 shell 命令又不想离开 Claude Code？`! git status` 或 `! npm test`，输出会直接进入对话，Claude 能看到结果接着干活

## 5. **Mac 用户注意**

如果 Option 组合键不生效，需要在终端里配一下：

- **iTerm2**：Settings → Profiles → Keys → 把 Left Option Key 设为 "Esc+"
- **Terminal.app**：Settings → Profiles → Keyboard → 勾选 "Use Option as Meta Key"
- **VS Code 终端**：搜索设置 `terminal.integrated.macOptionIsMeta`，设为 true

改完重启终端就好。

## 速查

**快捷键：**

- Enter —— 发送消息
- Option/Alt+Enter —— 换行
- Ctrl+C —— 打断回答
- Esc Esc —— 撤回上一步
- Ctrl+G —— 用编辑器写提示词
- Ctrl+V —— 粘贴图片
- Option/Alt+P —— 切换模型
- Option/Alt+O —— 切换快速模式
- Option/Alt+T —— 切换深度思考
- Shift+Tab —— 切换权限模式

**常用命令：**

- `/compact` —— 压缩对话释放上下文
- `/clear` —— 清空对话重来
- `/cost` —— 查看 token 用量
- `/copy` —— 复制最后一次回答
- `/context` —— 查看上下文占用
- `@` —— 引用文件（自动补全）
- `! 命令` —— 在对话中跑 shell 命令

以上基于 2026 年 3 月的版本，后续可能有变化。不确定的时候，`/help` 能看到最新的完整列表。
