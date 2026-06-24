# Feature Requests

Capabilities requested by the user.

---

## [FEAT-20260417-001] openclaw_search_integration

**Logged**: 2026-04-17T16:05:00+08:00
**Priority**: medium
**Status**: pending
**Area**: backend

### Requested Capability
将 SearXNG 搜索集成到 OpenClaw 主工作流，实现 AI 搜索功能

### User Context
- 已部署 SearXNG 服务 (http://192.168.5.188:4000)
- 已配置环境变量 SEARXNG_URL
- 已安装 searxng skill
- 需要验证 Gateway 重启后 skill 是否能被主工作流调用

### Complexity Estimate
simple

### Suggested Implementation
1. 验证 Gateway 环境变量加载
2. 测试主工作流中调用 searxng skill
3. 添加搜索工具到默认工具集

### Metadata
- Frequency: first_time
- Related Features: searxng, web-search

---
