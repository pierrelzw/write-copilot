# Claude Code 快捷键指南：新手必知的高效操作

> 按场景整理 Claude Code 最值得记住的快捷键和命令

刚开始用 Claude Code 的时候，我就是傻乎乎地打字、回车、等回答、再打字。能用是能用，但老觉得哪里不对劲 —— 想换个行，结果直接发出去了；想打断它，不知道按什么；眼看上下文快满了，干着急。

后来陆续发现了一些快捷键，每次都是"早知道就好了"的感觉。整理一下，省得你也走弯路。

![Claude Code 快捷键全景图：输入编辑、控制行为、上下文管理、实用命令、Mac 配置五大分类](./imgs/01-infographic-shortcut-overview.png)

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

![控制 Claude 的行为：Ctrl+C 打断、Esc Esc 撤回、Option+P 切模型、Option+O 快速模式、Option+T 深度思考、Shift+Tab 权限模式](./imgs/02-infographic-control-shortcuts.png)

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

![实用命令工具箱：上下文管理（/compact、/clear、/context）和效率工具（/cost、/copy、@、!）](./imgs/03-infographic-useful-commands.png)

## 5. **值得一试的内置命令**

除了快捷键和基础命令，Claude Code 还有一些内置命令，用了一阵子才偶然碰到，但每个都挺实用。

**`/btw` —— 插一句题外话**

Claude 正在干活，突然想问个不相关的问题 —— 比如"那个函数叫什么来着？"但又不想打断当前任务、污染对话上下文。`/btw 你的问题` 会单独回答，不计入对话历史。不过 `/btw` 没有工具权限，不能读文件或跑命令，只能基于当前上下文回答。

**`/diff` —— 查看改动**

Claude 改了好几个文件，想在提交前看看到底动了什么？`/diff` 打开一个交互式的 diff 查看器，方向键在文件之间切换，左右键还能切换"git diff"和"每轮对话的改动"两种视图。

**`/resume` —— 继续上次的对话**

昨天的对话还没做完？`/resume` 可以恢复之前的会话，Claude 会记得上次的上下文。直接输入 `/resume` 会弹出最近的会话列表供选择。

**`/branch` —— 分叉对话**

想试一个不同的方案，又不想丢掉当前的进展？`/branch` 在当前位置创建一个分支，两条线互不影响，随时可以切回来。

**`/memory` —— 教 Claude 了解你的项目**

`/memory` 可以编辑 CLAUDE.md 配置文件，在里面写上项目约定、编码规范、个人偏好等。Claude 每次启动都会读这些内容，不用每次对话都重复交代。

**`/doctor` —— 检查环境**

安装完发现有些功能不正常？`/doctor` 会检查网络连接、PATH 配置、目录权限等常见问题，帮你定位故障。

## 6. **Mac 用户注意**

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
- `/btw` —— 插一句题外话，不污染上下文
- `/diff` —— 交互式查看代码改动
- `/resume` —— 恢复之前的对话
- `/branch` —— 分叉对话，试不同方案
- `/memory` —— 编辑 CLAUDE.md 项目配置
- `/doctor` —— 检查环境、定位故障

以上基于 2026 年 3 月的版本，后续可能有变化。不确定的时候，`/help` 能看到最新的完整列表。
