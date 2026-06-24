# TOOLS.md - Tool Configuration & Notes

> Document tool-specific configurations, gotchas, and credentials here.

---

## Credentials Location

All credentials stored in `.credentials/` (gitignored):
- `example-api.txt` — Example API key

---

## SearXNG

**Status:** ✅ Working

**Configuration:**
- URL: http://192.168.5.188:4000
- 部署位置: NAS (192.168.5.188) Docker
- 端口: 4000 (映射到容器 8080)
- 搜索引擎: 百度、必应、搜狗、360搜索（国内引擎）

**Gotchas:**
- 国外引擎（Google、DuckDuckGo）已禁用，国内网络会超时
- JSON API 需要启用 format=json 参数

**Common Operations:**
```bash
# 基础搜索
uv run ~/.openclaw/workspace/skills/searxng/scripts/searxng.py search "关键词"

# 指定数量
uv run ~/.openclaw/workspace/skills/searxng/scripts/searxng.py search "关键词" -n 20

# JSON格式
uv run ~/.openclaw/workspace/skills/searxng/scripts/searxng.py search "关键词" --format json

# 图片搜索
uv run ~/.openclaw/workspace/skills/searxng/scripts/searxng.py search "关键词" --category images
```

---

## Wake-on-LAN (台式机唤醒)

**Status:** ✅ Working

**Configuration:**
- 目标: 台式机 192.168.5.234
- MAC地址: 00:E0:4C:68:02:D6
- 工具: wakeonlan

**Common Operations:**
```bash
# 唤醒台式机
wakeonlan 00:E0:4C:68:02:D6
```

---

## 无人直播台式机（192.168.5.173）

**Status:** ⏳ 待配置

**Configuration:**
- IP: 192.168.5.173
- 系统: Windows
- 账号: Administrator（超级管理员）
- 密码: xuzhenru1985
- 用途: 挂机无人直播，跑OBS推流 + RVC实时变声
- 备注: 配置较低，专门用来做睡眠音乐号无人直播的挂机机器

---

## SSH 免密登录

**Status:** ✅ Working

**Configuration:**
- NAS: 192.168.5.188 (beyond/Abcd@12345)
- 软路由: 192.168.5.1 (root)
- 台式机（主力）: 192.168.5.234 (Administrator / Abcd@123456）
- 台式机（无人直播）: 192.168.5.173 (Administrator / xuzhenru1985)
- OpenClaw: 192.168.5.228 (zhunao)
- **笔记本（Windows）: 192.168.5.226**
  - 登录账号: 15999
  - 密码: Abcd@123456
- **WSL2 Ubuntu（在笔记本内）**
  - 账号: xiaoshan
  - 密码: xuzhenru1985
- **小山（已迁移到NAS VM）: 192.168.5.144**
  - 账号: xiaoshan
  - 密码: xuzhenru1985

**进入方式：**
- 进入笔记本：直接使用笔记本账号密码登录
- 进入WSL2 Ubuntu：先远程桌面到笔记本，再打开WSL2终端

**Gotchas:**

---

## OpenClaw Gateway

**Status:** ✅ Working

**Configuration:**
- 地址: http://192.168.5.228:18789
- 控制面板: http://192.168.5.228:18789
- 配置文件: ~/.openclaw/openclaw.json

**Common Operations:**
```bash
# 查看状态
openclaw gateway status

# 重启网关
openclaw gateway restart

# 运行诊断
openclaw doctor --non-interactive
```

---

## NAS 文件挂载

**Status:** ✅ Working

**Configuration:**
- 挂载点: /mnt/nas-openclaw/
- 来源: NAS (192.168.5.188) /vol2/1001/openclawfile

**Directory Structure:**
```
/mnt/nas-openclaw/
├── 01_个人空间/
├── 02_工作文档/
├── 03_文档资料/          # 我的文档 → 03_文档资料/诸葛工作文件/
├── 04_多媒体资源/
├── 05_代码脚本/          # 我的脚本 → 05_代码脚本/诸葛脚本/
├── 06_项目文件/
├── 07_下载/
├── 08_备份归档/          # 备份文件
├── 09_书籍资料/
└── 技能包/               # OpenClaw技能包
```

**Gotchas:**
- 所有输出必须保存到NAS，禁止在本地创建假文件夹
- 本地只保留: AGENTS.md, SOUL.md, TOOLS.md, 配置文件等

---

---

## TG频道搬运机器人

**Status:** ✅ Working

**项目路径:** `/mnt/nas-openclaw/05_代码脚本/诸葛脚本/tg-channel-bot/`

**技术栈:** Telethon + GOST代理 + SOCKS5

### 当前配置

| 项 | 值 |
|------|---------|
| 源频道（3个） | @baipiaou 白嫖资源、@txwl666 通信网络、@shumozy 书墨资源 |
| 目标频道 | @MRZYQBS 每日资源情报社 |
| 机器人 | @dashan2003_bot (大山) |
| 用户账号 | 如风 (@zeus89757) - 用于读取公开频道 |
| 2FA密码 | Abcd@123456 |
| 代理协议 | GOST SOCKS5 → 127.0.0.1:1081 |
| 代理方式 | WebSocket隧道连接远程代理 |

### 已移除的频道
- @me888888888888 小声逼逼 — 影视+广告多
- @Tribebrook 小小溪部落 — 抽奖内容多

### 核心特性
- last_id防重复机制（记录每个频道最后搬运到的消息ID）
- 广告过滤三层：硬性关键词、格式识别(#互推)、敏感标签+推广链接
- 推广尾巴清理：自动截断🗒📢📖🌟等emoji标记行
- 相册分组发送
- 断线自动重连
- 原子化文件写入

### 管理命令

```bash
# 进入项目目录
cd /mnt/nas-openclaw/05_代码脚本/诸葛脚本/tg-channel-bot/

# 首次设置（API ID / Hash / 频道配置）
./manage.sh setup

# 启动监控（后台运行）
./manage.sh start

# 停止
./manage.sh stop

# 重启
./manage.sh restart

# 查看状态
./manage.sh status

# 查看日志
./manage.sh logs
# 或直接 tail
./manage.sh status  # 状态
./manage.sh test    # 测试连接
tail -f logs/bot.log

# 添加新的源频道
./manage.sh add-source mychannel

# 一次性搬运最近消息
./manage.sh forward

# 试跑模式（不发送只预览）
./manage.sh dry-run
```

### 目录结构

```
tg-channel-bot/
├── main.py            # 主程序入口
├── mirror_bot.py      # 核心搬运逻辑
├── manage.sh          # 便捷管理脚本
├── config/
│   ├── config.json    # 配置文件（源频道、目标、过滤规则）
│   └── last_ids.json  # 各频道最新已搬运的消息ID
├── data/
│   └── sent_ids.json  # 去重记录
├── logs/
│   └── bot.log        # 运行日志
├── bot.pid            # 进程PID
└── README.md          # 使用说明文档
```

### 重要维护说明

1. **代理依赖** — GOST必须运行在NAS上，否则连不上Telegram
2. **首次启动前** — 需要先在 my.telegram.org 申请 API ID 和 API Hash（已申请过，凭证在 config.json 里）
3. **换代理需更新** — 如果重搭GOST/换VPS，config里account.proxy地址要同步改
4. **频道改名会导致失效** — 源频道改名后需要手动更新配置
5. **Telethon session文件** — 在 data/ 下，删掉会重新登录验证
6. **定时任务** — 当前是轮询模式，如有需要可配 cron 定时搬运

### 关联项目
- 流量卡推广（172号卡/浩卡联盟一级代理）— 后续在TG频道定时发布流量卡海报
- 路径记录文件：`/mnt/nas-openclaw/06_项目文件/`

---

## Feishu Bots

**Status:** ✅ Working

**Configuration:**
- 诸葛: main_feishu (App ID: cli_a96b83b3834a9bd8)
- 策华: chehua_feishu
- 文安: wenan_feishu (App ID: cli_a96d7327e5b8dbc9)
- 申鹤: shenhe_feishu (App ID: cli_a96283deddb8dbd8)

---

## 📚 重要参考文档索引

### OpenClaw 配置文档
| 文档 | 位置 | 用途 |
|------|------|------|
| **OpenClaw完全指南-提取版** | `/mnt/nas-openclaw/03_文档资料/诸葛工作文件/OpenClaw完全指南-提取版.txt` | **详细配置参考** - 配置项说明、最佳实践、问题排查 |
| OpenClaw使用实践与深度分析报告 | `/mnt/nas-openclaw/03_文档资料/诸葛工作文件/OpenClaw使用实践与深度分析报告.md` | 使用心得和问题分析 |
| 多Agent协同工作系统实施手册 | `/mnt/nas-openclaw/03_文档资料/多Agent协同工作系统-完整实施手册_v1.0.md` | 多Agent部署指南 |

**何时查阅：**
- 配置新功能或修改配置前 → 先看完全指南
- 遇到奇怪问题 → 查实践报告
- 部署新Agent → 看实施手册

---

## Writing Preferences

- 直接高效，少说废话
- 行动胜于言辞
- 遇到问题先尝试解决，不轻易说"不行"
- 重要信息必须记录到文件

---

## GitHub CLI (gh)

**Status:** ✅ Authenticated

**Account:** zeus89757

**Token Name:** openclaw
**Token Type:** Personal Access Token (Classic)
**Scope:** repo, write:packages, read:user
**Expires:** 2026-07-18
**Created:** 由儒哥在 GitHub Settings 生成

**Token Value (已脱敏):** `github_pat_11BAFRBEY02m2MsdhCv75a_MeNLJFhBkCkYzZ2wu...` (完整token保存在本地keyring，不在git提交)

**Common Operations:**
```bash
# 看状态
gh auth status

# 搜索仓库
github search repos "query" --sort stars --limit 10

# 读仓库
gh repo view owner/repo
```

**注意：** token保存在系统keyring里，`gh auth status` 可验证。首次配置在 `~/.config/gh/`。

---

*Add whatever helps you do your job. This is your cheat sheet.*
