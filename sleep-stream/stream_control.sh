#!/bin/bash
# ============================================
# 睡眠音乐直播 - 推流控制脚本
# ============================================

BASE_DIR="/vol2/1001/sleep-stream"
MUSIC_DIR="$BASE_DIR/music"
BG_DIR="$BASE_DIR/bg"
PID_FILE="$BASE_DIR/stream.pid"
LOG_FILE="$BASE_DIR/stream.log"
STATE_FILE="$BASE_DIR/stream_state.json"

# === 抖音推流配置（需要儒哥提供，先占位）===
RTMP_URL="\${DOUYIN_RTMP_URL:-YOUR_RTMP_URL}"
STREAM_KEY="\${DOUYIN_STREAM_KEY:-YOUR_STREAM_KEY}"

# === 获取当前使用的素材 ===
current_music() { cat "$STATE_FILE" 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin).get('music','default'))" 2>/dev/null || echo "default"; }
current_bg() { cat "$STATE_FILE" 2>/dev/null | python3 -c "import json,sys; print(json.load(sys.stdin).get('bg','night'))" 2>/dev/null || echo "night"; }

# === 设置素材 ===
set_music() {
    local name=$1
    local file="$MUSIC_DIR/${name}.mp3"
    if [ ! -f "$file" ]; then
        echo "❌ 音频不存在: $file"
        echo "可用音频:" && ls "$MUSIC_DIR"/*.mp3 2>/dev/null | xargs -n1 basename
        return 1
    fi
    python3 -c "import json; f=open('$STATE_FILE','w'); json.dump({'music':'$name','bg':'\$(current_bg)'},f)"
    echo "✅ 音频已切换: $name"
}

set_bg() {
    local name=$1
    local file="$BG_DIR/bg_${name}.mp4"
    if [ ! -f "$file" ]; then
        echo "❌ 背景不存在: $file"
        echo "可用背景:" && ls "$BG_DIR"/bg_*.mp4 2>/dev/null | xargs -n1 basename
        return 1
    fi
    python3 -c "import json; f=open('$STATE_FILE','w'); json.dump({'music':'$(current_music)','bg':'$name'},f)"
    echo "✅ 背景已切换: $name"
}

# === 启动推流 ===
start_stream() {
    if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
        echo "⚠️  直播已在运行中 (PID: $(cat $PID_FILE))"
        return 1
    fi

    local music_name=$(current_music)
    local bg_name=$(current_bg)
    local music_file="$MUSIC_DIR/${music_name}.mp3"
    local bg_file="$BG_DIR/bg_${bg_name}.mp4"

    if [ ! -f "$music_file" ]; then
        music_file=$(ls "$MUSIC_DIR"/*.mp3 2>/dev/null | head -1)
        [ -z "$music_file" ] && { echo "❌ 没有音频文件"; return 1; }
    fi
    if [ ! -f "$bg_file" ]; then
        bg_file=$(ls "$BG_DIR"/bg_*.mp4 2>/dev/null | head -1)
        [ -z "$bg_file" ] && { echo "❌ 没有背景文件"; return 1; }
    fi

    echo "🚀 启动直播推流..."
    echo "   音频: $music_file"
    echo "   背景: $bg_file"
    echo "   推流: $RTMP_URL/$STREAM_KEY"

    nohup ffmpeg -stream_loop -1 -i "$bg_file" \
         -stream_loop -1 -i "$music_file" \
         -c:v libx264 -preset ultrafast -b:v 800k -r 30 -pix_fmt yuv420p \
         -c:a aac -b:a 128k -ar 44100 \
         -f flv "$RTMP_URL/$STREAM_KEY" \
         -progress "$LOG_FILE" -nostats \
         >> "$LOG_FILE" 2>&1 &

    echo $! > "$PID_FILE"
    echo "✅ 直播已启动 (PID: $(cat $PID_FILE))"
}

# === 停止推流 ===
stop_stream() {
    if [ ! -f "$PID_FILE" ]; then
        echo "⚠️  直播未在运行"
        return 1
    fi
    local pid=$(cat "$PID_FILE")
    if kill $pid 2>/dev/null; then
        echo "🛑 直播已停止 (PID: $pid)"
        rm -f "$PID_FILE"
    else
        echo "⚠️  进程已不存在"
        rm -f "$PID_FILE"
    fi
}

# === 查看状态 ===
status() {
    if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
        local pid=$(cat "$PID_FILE")
        local runtime=$(ps -o etime= -p $pid 2>/dev/null | xargs)
        local music=$(current_music)
        local bg=$(current_bg)
        echo "✅ 直播运行中"
        echo "   PID: $pid"
        echo "   运行时间: $runtime"
        echo "   音频: $music"
        echo "   背景: $bg"
        
        # 检查推流是否正常（最近30秒是否有数据输出）
        local last_update=$(stat -c %Y "$LOG_FILE" 2>/dev/null)
        local now=$(date +%s)
        local gap=$((now - last_update))
        if [ $gap -gt 60 ]; then
            echo "   ⚠️ 警告: 推流可能已断开 ($gap 秒无输出)"
        else
            echo "   推流状态: 正常"
        fi
    else
        echo "⭕ 直播未运行"
    fi
}

# === 列出可用素材 ===
list() {
    echo "===== 可用音频 ====="
    ls -lh "$MUSIC_DIR"/*.mp3 2>/dev/null | awk '{print "  " $NF " (" $5 ")"}'
    echo ""
    echo "===== 可用背景 ====="
    ls -lh "$BG_DIR"/bg_*.mp4 2>/dev/null | awk '{print "  " $NF " (" $5 ")"}'
}

# === 帮助 ===
help() {
    echo "🎵 睡眠音乐直播控制"
    echo "======================"
    echo "  start       启动直播"
    echo "  stop        停止直播"
    echo "  status      查看状态"
    echo "  list        列出素材"
    echo "  music <名>  切换音频"
    echo "  bg <名>     切换背景"
    echo ""
    echo "示例:"
    echo "  $0 start           # 启动直播"
    echo "  $0 music rain      # 切换到雨声"
    echo "  $0 bg ocean        # 切换到海洋背景"
    echo "  $0 stop            # 停止直播"
}

# === 主入口 ===
case "${1:-help}" in
    start)   start_stream ;;
    stop)    stop_stream ;;
    status)  status ;;
    list)    list ;;
    music)   set_music "${2:-default}" ;;
    bg)      set_bg "${2:-night}" ;;
    *)       help ;;
esac
