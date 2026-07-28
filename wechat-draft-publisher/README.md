# 微信公众号草稿发布工具

将HTML格式的文章自动推送到微信公众号草稿箱的Claude Code Skill。

## 功能特性

- ✅ 自动获取和缓存access_token
- ✅ 支持上传封面图片
- ✅ 创建公众号草稿文章
- ✅ 智能错误处理和重试机制
- ✅ 支持命令行和交互式两种模式
- ✅ 完整的日志输出
- ✅ 支持统一配置目录（推荐）和旧配置兼容

## 快速开始

### 1. 安装依赖

```bash
pip install requests
```

### 2. 配置微信公众号凭证

创建配置文件（任选一种位置）：

**项目级配置：**
```bash
mkdir -p .vibe-writer/accounts/我的公众号
cat > .vibe-writer/accounts/我的公众号/config.json <<'EOF'
{
  "appid": "wx1234567890abcdef",
  "appsecret": "your_appsecret_here"
}
EOF
```

**用户级配置：**
```bash
mkdir -p ~/.vibe-writer/config/accounts/我的公众号
cat > ~/.vibe-writer/config/accounts/我的公众号/config.json <<'EOF'
{
  "appid": "wx1234567890abcdef",
  "appsecret": "your_appsecret_here"
}
EOF
```

**配置文件位置：**
1. 传入的 `--config` 参数
2. 项目级：`.vibe-writer/accounts/{账号名}/config.json`
3. 用户级：`~/.vibe-writer/config/accounts/{账号名}/config.json`

### 3. 安装Skill

将此skill复制到Claude Code的skills目录：

```bash
mkdir -p ~/.claude-code/skills
cp -r . ~/.claude-code/skills/wechat-draft-publisher
```

## 使用方法

### 方式1：通过Claude Code Skill（推荐）

在Claude Code中直接说：

```
把这篇文章推送到公众号草稿
标题：Claude Skills：让AI助手秒变领域专家
作者：AI技术观察
封面：./cover.png
内容：article.html
```

或者：

```
推送到公众号：article.html
```

### 方式2：命令行直接调用

**基本用法：**

```bash
python3 publisher.py --title "文章标题" --content article.html
```

**完整参数：**

```bash
python3 publisher.py \
  --title "Claude Skills：让AI助手秒变领域专家" \
  --content article.html \
  --author "AI技术观察" \
  --cover cover.png \
  --digest "本文介绍了Claude Code的Skills系统"
```

**交互式模式：**

```bash
python3 publisher.py --interactive
```

## 参数说明

| 参数 | 简写 | 说明 | 必填 |
|------|------|------|------|
| `--title` | `-t` | 文章标题 | ✅ |
| `--content` | `-c` | HTML内容文件路径 | ✅ |
| `--author` | `-a` | 作者名称 | ❌ |
| `--cover` | - | 封面图片路径 | ❌ |
| `--digest` | `-d` | 文章摘要 | ❌ |
| `--interactive` | - | 交互式模式 | ❌ |
| `--config` | - | 配置文件路径 | ❌ |

## 工作流程

```
┌─────────────────┐
│  读取配置文件   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 获取access_token│ ←── 缓存机制（7200秒有效期）
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  上传封面图片   │ ←── 可选步骤
│  获取media_id   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 组装文章数据    │
│ (标题/内容/封面)│
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ 调用draft/add   │
│ 创建草稿        │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  返回结果       │
└─────────────────┘
```

## 常见问题

### Q1: 报错"配置文件不存在"

**解决方案（推荐统一配置）：**
```bash
mkdir -p ~/.vibe-writer/config/accounts/我的公众号
echo '{"appid":"your_appid","appsecret":"your_appsecret"}' > ~/.vibe-writer/config/accounts/我的公众号/config.json
```

**解决方案（用户级配置）：**
```bash
mkdir -p ~/.vibe-writer/config/accounts/我的公众号
echo '{"appid":"your_appid","appsecret":"your_appsecret"}' > ~/.vibe-writer/config/accounts/我的公众号/config.json
```

### Q2: 报错"获取access_token失败"

**可能原因：**
- AppID或AppSecret配置错误
- 公众号未认证
- IP白名单未配置

**解决方案：**
1. 检查配置文件中的AppID和AppSecret是否正确
2. 确认公众号已认证（订阅号需要认证才能调用接口）
3. 在公众平台添加服务器IP到白名单

### Q3: 报错"上传图片失败"

**可能原因：**
- 图片格式不支持（支持：jpg/jpeg/png/bmp）
- 图片大小超过限制（封面图需小于2MB）

**解决方案：**
- 转换图片格式或压缩图片大小

### Q4: token缓存在哪里？

缓存文件：`~/.vibe-writer/config/accounts/token_cache.json`

包含：
- `access_token`: token值
- `expires_at`: 过期时间戳
- `updated_at`: 更新时间

## 文件结构

```
wechat-draft-publisher/
├── SKILL.md                       # Skill配置文件
├── publisher.py                   # Python核心脚本
├── config.json.example            # 配置文件模板
└── README.md                      # 使用文档
```

## 技术说明

- **语言**: Python 3.6+
- **依赖**: requests
- **接口**: 微信公众平台 REST API
  - `GET /cgi-bin/token` - 获取access_token
  - `POST /cgi-bin/material/add_material` - 上传图片素材
  - `POST /cgi-bin/draft/add` - 创建草稿

## 安全建议

1. **保护配置文件**
   ```bash
   chmod 600 ~/.vibe-writer/config/accounts/你的公众号名/config.json
   ```

2. **不要提交配置文件到版本控制**
   ```bash
   echo "config.json" >> .gitignore
   echo ".vibe-writer/" >> .gitignore
   ```

3. **定期轮换AppSecret**
   - 在微信公众平台重置AppSecret
   - 更新配置文件

## 更新日志

### v1.1.0 (2026-01-01)
- ✅ 支持统一配置目录 ~/.vibe-writer/config/

### v1.0.0 (2025-12-28)
- ✅ 初始版本发布
- ✅ 支持access_token缓存
- ✅ 支持上传封面图片
- ✅ 支持创建草稿文章
- ✅ 交互式和命令行两种模式

## 许可证

MIT License

## 反馈与贡献

如有问题或建议，欢迎提Issue或PR！