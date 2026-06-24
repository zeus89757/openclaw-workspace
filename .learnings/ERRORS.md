# Errors

Command failures and integration errors.

---

## [ERR-20260417-001] searxng_settings_validation

**Logged**: 2026-04-17T16:05:00+08:00
**Priority**: medium
**Status**: resolved
**Area**: infra

### Summary
SearXNG 自定义 settings.yml 格式验证失败，导致容器循环重启

### Error
```
ValueError: Invalid settings.yml
[ERROR] Unexpected exit from worker-1
[INFO] Shutting down granian
```

### Context
- 尝试使用完整自定义配置替换默认配置
- 配置文件中可能存在格式错误或缺少必需字段
- 容器启动后立即退出，进入重启循环

### Suggested Fix
使用 `use_default_settings: true` 作为基础，只覆盖需要修改的部分：
```yaml
use_default_settings: true

server:
  secret_key: "your-secret-key"
  limiter: false

search:
  formats:
    - html
    - json
```

### Resolution
- **Resolved**: 2026-04-17T16:00:00+08:00
- **Solution**: 改用最小化覆盖配置方案
- **Notes**: 成功部署并运行

### Metadata
- Reproducible: yes
- Related Files: ~/docker/searxng/settings.yml
- See Also: LRN-20260417-001

---
