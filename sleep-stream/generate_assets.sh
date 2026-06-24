#!/bin/bash
# ============================================
# 睡眠音乐直播 - 素材自动生成脚本
# 部署目标：NAS 192.168.5.188
# ============================================

NAS_HOST="beyond@192.168.5.188"
BASE_DIR="/vol2/1001/sleep-stream"
MUSIC_DIR="$BASE_DIR/music"
BG_DIR="$BASE_DIR/bg"

echo "🎵 睡眠直播素材生成器"
echo "========================="

# -- 1. 生成各种白噪音 --
generate_noise() {
    local name=$1
    local color=$2
    local desc=$3
    
    echo "🎧 生成 $desc ($name)..."
    ssh $NAS_HOST "ffmpeg -f lavfi -i \"anoisesrc=color=$color:duration=7200:sample_rate=44100\" \
        -af \"volume=0.15, afade=t=in:d=5, afade=t=out:st=7195:d=5\" \
        -c:a libmp3lame -b:a 128k \
        \"$MUSIC_DIR/${name}_2h.mp3\" -y -loglevel error"
    echo "   ✅ $MUSIC_DIR/${name}_2h.mp3"
}

# -- 2. 生成雨声音效（用白噪音+滤波器模拟）--
generate_rain() {
    echo "🌧️  生成模拟雨声..."
    ssh $NAS_HOST "ffmpeg -f lavfi -i \"anoisesrc=color=pink:duration=7200:sample_rate=44100\" \
        -af \"volume=0.12, highpass=f=500, lowpass=f=4000, afade=t=in:d=5, afade=t=out:st=7195:d=5\" \
        -c:a libmp3lame -b:a 128k \
        \"$MUSIC_DIR/rain_2h.mp3\" -y -loglevel error"
    echo "   ✅ $MUSIC_DIR/rain_2h.mp3"
}

# -- 3. 生成冥想音钵（低频正弦波）--
generate_bowl() {
    echo "🔔 生成冥想音钵..."
    ssh $NAS_HOST "ffmpeg -f lavfi -i \"sine=frequency=136.1:duration=7200\" \
        -af \"volume=0.08, afade=t=in:d=10, afade=t=out:st=7190:d=10\" \
        -c:a libmp3lame -b:a 128k \
        \"$MUSIC_DIR/bowl_136hz_2h.mp3\" -y -loglevel error"
    echo "   ✅ $MUSIC_DIR/bowl_136hz_2h.mp3"
}

# -- 4. 生成篝火声（用裂纹噪声模拟）--
generate_fire() {
    echo "🔥 生成篝火声..."
    ssh $NAS_HOST "ffmpeg -f lavfi -i \"anoisesrc=color=brown:duration=7200:sample_rate=44100\" \
        -af \"volume=0.1, highpass=f=200, lowpass=f=2000, aecho=0.8:0.7:20:0.5, afade=t=in:d=5, afade=t=out:st=7195:d=5\" \
        -c:a libmp3lame -b:a 128k \
        \"$MUSIC_DIR/fire_2h.mp3\" -y -loglevel error"
    echo "   ✅ $MUSIC_DIR/fire_2h.mp3"
}

# -- 5. 生成海浪声 --
generate_ocean() {
    echo "🌊 生成海浪声..."
    ssh $NAS_HOST "ffmpeg -f lavfi -i \"anoisesrc=color=pink:duration=7200:sample_rate=44100\" \
        -af \"volume=0.1, lowpass=f=800, tremolo=f=0.08:d=0.7, afade=t=in:d=5, afade=t=out:st=7195:d=5\" \
        -c:a libmp3lame -b:a 128k \
        \"$MUSIC_DIR/ocean_2h.mp3\" -y -loglevel error"
    echo "   ✅ $MUSIC_DIR/ocean_2h.mp3"
}

# -- 6. 生成背景视频（渐变色+动态字幕）--
generate_bg() {
    local name=$1
    local color1=$2
    local color2=$3
    local text=$4
    
    echo "🎬 生成背景: $name..."
    ssh $NAS_HOST "ffmpeg -f lavfi -i \"color=c=$color1:s=1920x1080:d=3600:r=1\" \
        -vf \"drawtext=text='$text':fontcolor=white@0.25:fontsize=48:x=(w-text_w)/2:y=h-th-80, \
             drawtext=text='%{localtime}:fontcolor=white@0.15:fontsize=36:x=w-tw-40:y=40, \
             drawtext=text='www.douyin.com':fontcolor=white@0.1:fontsize=24:x=40:y=h-th-40\" \
        -c:v libx264 -preset ultrafast -crf 28 -pix_fmt yuv420p \
        \"$BG_DIR/bg_${name}.mp4\" -y -loglevel error"
    echo "   ✅ $BG_DIR/bg_${name}.mp4"
}

# ============ 执行生成 ============

echo ""
echo "===== 第一步：音频素材 ====="

generate_noise "brown" "brown" "棕色噪音(深沉)"
generate_noise "pink" "pink" "粉色噪音(均衡)"  
generate_noise "white" "white" "白噪音(经典)"
generate_rain
generate_ocean
generate_bowl
generate_fire

echo ""
echo "===== 第二步：背景画面 ====="

generate_bg "night" "0a1628" "0d1b2a" "🌙  深 夜 陪 伴"
generate_bg "rain" "1a1a2e" "16213e" "🌧️  雨 夜 入 眠"
generate_bg "ocean" "0d2137" "123456" "🌊  海 浪 声 音"
generate_bg "forest" "0f1a0f" "1a2f1a" "🌲  森 林 静 谧"
generate_bg "fire" "1a0f05" "2a150a" "🔥  篝 火 温 暖"

echo ""
echo "===== ✅ 素材生成完成 ====="
echo "素材位置: $MUSIC_DIR 和 $BG_DIR"
ssh $NAS_HOST "echo '音频文件:' && ls -lh $MUSIC_DIR/ && echo '' && echo '背景文件:' && ls -lh $BG_DIR/"
