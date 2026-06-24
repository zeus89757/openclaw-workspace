# Learnings

Corrections, insights, and knowledge gaps captured during development.

**Categories**: correction | insight | knowledge_gap | best_practice

---

## [LRN-20260417-001] best_practice

**Logged**: 2026-04-17T16:05:00+08:00
**Priority**: high
**Status**: pending
**Area**: infra

### Summary
SearXNG 部署最佳实践：使用 use_default_settings + 国内搜索引擎配置

### Details
1. **配置文件格式问题**：完整自定义 settings.yml 格式验证严格，容易出错
   - 解决方案：使用 `use_default_settings: true` + 最小化覆盖

2. **JSON API 403 问题**：默认只启用 html 格式
   - 解决方案：添加 `search.formats: [html, json]`

3. **搜索引擎超时**：国内网络环境下国外引擎（Google、DuckDuckGo、Brave）全部超时
   - 解决方案：启用国内引擎（百度、必应、搜狗、360），禁用国外引擎

4. **Skill 脚本 bug**：`Console.print()` 不支持 `file` 参数
   - 解决方案：改用 `rprint()` 函数

### Suggested Action
将以上经验推广到 AGENTS.md 和 TOOLS.md

### Metadata
- Source: deployment
- Related Files: 
  - ~/docker/searxng/settings.yml
  - ~/docker/searxng/docker-compose.yml
  - ~/.openclaw/workspace/skills/searxng/scripts/searxng.py
- Tags: searxng, docker, deployment, networking
- Pattern-Key: deploy.searxng
- Recurrence-Count: 1
- First-Seen: 2026-04-17
- Last-Seen: 2026-04-17

---

## [LRN-20260417-002] correction

**Logged**: 2026-04-17T21:56:00+08:00
**Priority**: critical
**Status**: pending
**Area**: config

### Summary
OpenClaw 多飞书账号配置的正确方法

### Details
1. **错误**：手工修改 openclaw.json 导致 Gateway 崩溃
   - 原因：没有使用官方命令 `openclaw channels add`
   - 正确做法：使用 `openclaw channels add --channel feishu --account <name>`

2. **错误**：恢复备份时使用了旧备份
   - 原因：没有意识到备份文件已过时
   - 正确做法：在配置完成后立即创建新备份

3. **错误**：添加 channel 前没有了解影响
   - 原因：没有阅读官方文档
   - 正确做法：先查看文档，了解操作影响

4. **错误**：连续操作，没有停顿验证
   - 原因：急于求成
   - 正确做法：每步操作后验证结果

### Suggested Action
1. 查看官方文档 `openclaw channels add --help`
2. 搜索网上成功案例
3. 制定详细操作方案
4. 询问确认后再执行
5. 每步验证后再下一步

### Metadata
- Source: error
- Related Files: ~/.openclaw/openclaw.json
- Tags: openclaw, feishu, configuration, multi-agent
- Pattern-Key: config.openclaw.multi-agent
- Recurrence-Count: 1
- First-Seen: 2026-04-17
- Last-Seen: 2026-04-17

---
