#!/usr/bin/env bash
# 秋招每日打卡：填四条线 → 追加进 README 进度表 + 自动 commit & push
set -uo pipefail
cd "$(dirname "$0")" || exit 1

M=$(date +%m); D=$(date +%d)
DATE_CN="$((10#$M))/$((10#$D))"
WD=("" "周一" "周二" "周三" "周四" "周五" "周六" "周日")
DOW=${WD[$(date +%u)]}

# 读上一次的力扣累计
PREV=$(grep -oE '累计[0-9]+' README.md | tail -1 | grep -oE '[0-9]+' || true)
PREV=${PREV:-0}

echo "── 今日打卡 $DATE_CN $DOW ──（直接回车 = 留空）"
read -r -p "力扣今天几题: " LC; LC=${LC:-0}
[[ "$LC" =~ ^[0-9]+$ ]] || LC=0
TOTAL=$((PREV + LC))
read -r -p "Agent 项目: " PROJ
read -r -p "八股: " BG
read -r -p "求职: " JOB
read -r -p "备注(可空): " NOTE

# 把竖线换成全角，免得打断 markdown 表格
san(){ printf '%s' "${1//|/／}"; }
ROW="| $DATE_CN $DOW | ${LC}题(累计${TOTAL}) | $(san "${PROJ:-—}") | $(san "${BG:-—}") | $(san "${JOB:-—}") | $(san "${NOTE:-—}") |"

# 在 <!-- ROWS-END --> 标记前插入新行（最新在最下、按天累积）
awk -v row="$ROW" '/<!-- ROWS-END -->/{print row} {print}' README.md > README.tmp && mv README.tmp README.md

git add -A
git commit -q -m "log: $DATE_CN $DOW · 力扣+${LC}(累计${TOTAL})" || { echo "（今天没有变化可提交）"; exit 0; }
if git push -q 2>/dev/null; then
  echo "✅ 已记录并推送：$DATE_CN $DOW ｜ 力扣累计 $TOTAL"
else
  echo "✅ 已本地提交：$DATE_CN $DOW ｜ ⚠️ push 未成功——确认已建 GitHub 远程后再 git push"
fi
