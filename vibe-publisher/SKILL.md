---
name: vibe-publisher
description: 发布调度中心。根据内容类型和目标平台，智能调度最合适的发布方案。当用户说"发布"、"群发"、"发布到"时触发。
---

# Vibe Publisher - 发布调度中心

## 触发条件

- 用户说"发布"、"群发"、"发布到"
- 写作流程中配图完成后需要发布
- 用户要求将内容发布到多个平台

## ⚠️ 前置配置检查

**重要**：在进入发布流程前，必须先检查用户可用的发布配置。

### 检查步骤

**Step 0: 配置检查**（在 Step 1 之前执行）

| 平台 | 技能 | 检查方式 | 可用时推荐 |
|------|------|----------|------------|
| 微信公众号 | baoyu-post-to-wechat | 检查配置（见下方） | 发布到公众号 |
| X (Twitter) | baoyu-post-to-x | 检查浏览器自动化是否可用 | 发布到 X |

### 微信公众号配置层级

**🥇 统一配置目录（推荐）**
```
~/.vibe-writer/config/accounts/账号名/config.json
```

**🥈 兼容旧配置**
```
~/.baoyu-skills/baoyu-post-to-wechat/EXTEND.md
~/.baoyu-skills/.env
~/.baoyu-skills/wechat-draft-publisher/config.json
```

**配置检查逻辑**（按优先级）：
1. 统一配置目录：`~/.vibe-writer/config/accounts/{账号名}/config.json`
2. baoyu 配置：`~/.baoyu-skills/baoyu-post-to-wechat/EXTEND.md`
3. baoyu 环境变量：`~/.baoyu-skills/.env`
4. 旧配置目录：`~/.baoyu-skills/wechat-draft-publisher/config.json`
5. 全部不存在 → 引导配置

### 统一配置目录

**推荐配置位置：** `~/.vibe-writer/config/`

```
~/.vibe-writer/config/
├── .env                    # API Keys
├── preferences.yaml        # 通用偏好
└── accounts/
    ├── 技术号/
    │   └── config.json
    └── 产品号/
        └── config.json
```

**公众号配置格式：**
```json
{
  "appid": "wx1234567890abcdef",
  "appsecret": "your_secret_here"
}
```

**一键配置：**
```bash
mkdir -p ~/.vibe-writer/config/accounts/我的公众号
cat > ~/.vibe-writer/config/accounts/我的公众号/config.json <<'EOF'
{
  "appid": "你的AppID",
  "appsecret": "你的AppSecret"
}
EOF
```

### X (Twitter) 配置

**检查方式**：检查浏览器自动化是否可用
- 需要本机安装 Chrome/Chromium
- 需要在 baoyu-post-to-x 中完成登录认证

### 输出规范

配置检查后，告知用户可用的发布平台：
```
✅ 检测到以下可用的发布平台：
- 微信公众号（已配置）
- X (Twitter)

请告诉我您要发布到哪个平台？
```

**配置缺失时的完整提示**：
```
⚠️ 微信公众号未配置

推荐配置方式（选择一种）：

🥇 统一配置目录（推荐）：
  文件：~/.vibe-writer/config/accounts/你的公众号名/config.json
  内容：
  {
    "appid": "你的AppID",
    "appsecret": "你的AppSecret"
  }

🥈 baoyu 旧配置：
  文件：~/.baoyu-skills/.env
  内容：
  WECHAT_APP_ID=你的AppID
  WECHAT_APP_SECRET=你的AppSecret

获取凭证：https://mp.weixin.qq.com → 开发 → 基本配置

配置完成后请重新触发发布流程。
```

## 工作流程

```
用户需求分析
    ↓
┌────────────────────────────────────────┐
│ 分析内容类型和目标平台                  │
│ - 内容类型：文章 / 短内容 / 帖子        │
│ - 目标平台：公众号 / X / 小红书 / ...   │
└────────────────────────────────────────┘
    ↓
┌────────────────────────────────────────┐
│ 确认发布顺序                           │
│ - 单平台发布                           │
│ - 多平台发布（按顺序或并行）            │
└────────────────────────────────────────┘
    ↓
执行发布 → 返回结果
```

## 支持的平台

| 平台 | 技能 | 内容类型 | 说明 |
|------|------|----------|------|
| 微信公众号 | baoyu-post-to-wechat | 文章、图文 | baoyu-skills 系列 |
| 微信公众号 | baoyu-markdown-to-html | Markdown转HTML | 格式化文章 |
| 微信公众号 | wechat-draft-publisher | 草稿发布 | 发布到草稿箱 |
| X (Twitter) | baoyu-post-to-x | 帖子、文章 | baoyu-skills 系列 |
| 小红书 | (规划中) | 笔记 | - |

## 使用引导步骤

### Step 1: 了解发布需求

用户需要回答：
1. 发布到哪些平台？（公众号 / X / 小红书 / 全部）
2. 是什么类型的内容？（长文章 / 短帖子 / 图文）
3. 是否需要定时发布？

### Step 2: 选择发布方案

列出所有可用和不可用的发布方案，让用户选择：

```
📋 发布方案列表：

微信公众号 ✅：
1. baoyu-post-to-wechat — API/CDP 发布，速度快
2. wechat-draft-publisher — 草稿箱发布，Python 脚本

X (Twitter) ✅：
3. baoyu-post-to-x — Chrome 浏览器发布

不可用 ❌：
4. 小红书 — 规划中

请选择方案序号，或直接告诉我要发布到哪个平台。
```

**规则**：
- 根据前置配置检查结果，标注每个方案可用/不可用
- 不可用的方案标注缺失原因
- 如果用户只说"发布到公众号"，列出公众号相关的所有可用方案让用户选择
- 不要自动跳过选择��必须让用户确认
- 多平台发布时，按顺序依次执行

### Step 3: 选择账号（仅微信公众号）

如果选择了微信公众号发布，检查有多少个可用账号：

```
📋 账号列表：

检测到 3 个公众号账号：
1. 技术号（~/.vibe-writer/config/accounts/技术号/config.json）
2. 产品号（~/.vibe-writer/config/accounts/产品号/config.json）
3. 运营号（~/.vibe-writer/config/accounts/运营号/config.json）

请选择：
- 输入序号选择单个账号
- 输入 "全部" 群发到所有账号
- 或使用 --account 参数指定
```

**规则**：
- 1个账号：直接使用
- 多个账号：让用户选择（单个/全部）
- 选择"全部"时，依次发布到每个账号并汇总结果
- 支持 `--account 账号名` 参数直接指定

### Step 4: 执行发布

调用对应的子技能执行发布。

### Step 5: 返回结果

返回各平台的发布结果（链接、发布时间等）。

## 子技能说明

### 1. baoyu-post-to-wechat (微信公众号)
- 适用：发布文章到公众号
- 方式：API 或 Chrome CDP
- 功能：支持文章、图文发布
- 使用：参见 `./baoyu-post-to-wechat/SKILL.md`

### 2. baoyu-markdown-to-html (文章格式化)
- 适用：将 Markdown 格式文章转换为微信公众号兼容的 HTML
- 功能：代码高亮、图片处理、样式适配
- 使用：参见 `./baoyu-markdown-to-html/SKILL.md`

### 3. wechat-draft-publisher (草稿发布)
- 适用：将 HTML 文章发布到微信公众号草稿箱
- 功能：支持封面图、标题、作者、摘要元数据
- 特点：Python 脚本，需要微信公众号 AppID/AppSecret
- 使用：参见 `./wechat-draft-publisher/SKILL.md`

### 4. baoyu-post-to-x (X/Twitter)
- 适用：发布到 X
- 方式：真实 Chrome 浏览器（绕过反自动化）
- 功能：普通帖子、图片帖子、视频帖子、X Articles 长文
- 使用：参见 `./baoyu-post-to-x/SKILL.md`

## 微信公众号发布工作流（推荐）

完整流程：
1. `doc-coauthoring` → 生成文章 (Markdown)
2. `baoyu-markdown-to-html` → 转换为 HTML
3. `baoyu-post-to-wechat` → 直接发布

或使用草稿箱：
1. `wechat-draft-publisher` → 发布到草稿箱

## 发布前检查清单

- [ ] 文章内容已定稿
- [ ] 配图已完成
- [ ] 标题和摘要已确定
- [ ] 目标平台账号已登录
- [ ] 检查敏感词/违禁词

## 输出格式

```markdown
## 发布结果

### 微信公众号
- 状态: ✅ 成功 / ❌ 失败
- 链接: [文章链接]
- 发布时间: [时间]

### X (Twitter)
- 状态: ✅ 成功 / ❌ 失败
- 链接: [帖子链接]
- 发布时间: [时间]
```

## 常见问题

**Q: 不知道选哪个发布方式？**
A: 问用户"要发布到哪个平台？"

**Q: 多平台发布顺序？**
A: 建议先公众号（需要审核），再 X（即时）

**Q: 发布失败怎么办？**
A: 检查错误信息，重试或手动发布