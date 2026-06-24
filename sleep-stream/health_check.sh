#!/bin/bash
# ============================================
# 睡眠音乐直播 - 健康监控脚本
# 由诸葛通过 SSH 调用，或设置 cron 自动运行
# ============================================

BASE_DIR="/vol2/1001/sleep-stream"
PID_FILE="$BASE_DIR/stream.pid"
LOG_FILE="$BASE_DIR/stream.log"
MONITOR_LOG="$BASE_DIR/monitor.log"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$MONITOR_LOG"
}

check_stream() {
    # 1. 检查进程是否存在
    if [ ! -f "$PID_FILE" ]; then
        log "⭕ 进程文件不存在 - 直播未运行"
        echo "STATUS:stopped|reason:no_pid_file"
        return 1
    fi

    local pid=$(cat "$PID_FILE")
    if ! kill -0 $pid 2>/dev/null; then
        log "❌ 进程 $pid 已死亡"
        rm -f "$PID_FILE"
        echo "STATUS:crashed|reason:process_dead|pid:$pid"
        return 2
    fi

    # 2. 检查推流是否有输出（最近60秒）
    local last_update=$(stat -c %Y "$LOG_FILE" 2>/dev/null)
    local now=$(date +%s)
    local gap=$((now - last_update))

    if [ $gap -gt 120 ]; then
        log "⚠️ 推流可能断开: ${gap}秒无输出"
        echo "STATUS:disconnected|reason:no_output|gap:${gap}s|pid:$pid"
        return 3
    fi

    # 3. 正常运行
    local runtime=$(ps -o etime= -p $pid 2>/dev/null | xargs)
    echo "STATUS:healthy|pid:$pid|runtime:$runtime|gap:${gap}s"
    return 0
}

# === 主逻辑 ===
result=$(check_stream)
status_code=$?

case $status_code in
    0) log "✅ $result" ;;
    1) log "⭕ $result" ;;
    2) log "💀 $result" ;;
    3) log "🔌 $result" ;;
esac

# 输出结果供诸葛解析
echo "$result"
