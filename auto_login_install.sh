#!/bin/sh

# ============================================================
#  广东财经大学 OpenWrt 校园网自动登录 - 一键安装脚本
#  作者: Jeoitim
#  说明: 自动下载、配置 login.sh 和 ping.sh，设置 crontab
# ============================================================

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 配置文件存放路径
SCRIPT_DIR="/root/auto_login"
BASE_URL="https://raw.githubusercontent.com/Jeoitim/gdufe-campus-network-auto-login/main"

# 打印横幅
echo "=============================================="
echo "  广东财经大学 OpenWrt 校园网自动登录"
echo "  一键安装脚本"
echo "=============================================="
echo ""

# 检查是否为 root 用户
if [ "$(id -u)" -ne 0 ]; then
    echo -e "${RED}[错误]${NC} 请使用 root 用户运行此脚本 (ssh root@192.168.1.1)"
    exit 1
fi

# 检查是否已安装 curl
if ! command -v curl > /dev/null 2>&1; then
    echo -e "${YELLOW}[提示]${NC} 正在安装 curl..."
    opkg update > /dev/null 2>&1
    opkg install curl > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo -e "${RED}[错误]${NC} curl 安装失败，请手动执行: opkg update && opkg install curl"
        exit 1
    fi
fi

# 获取用户输入
echo -e "${GREEN}请输入您的学号:${NC}"
read USER_ACCOUNT

echo -e "${GREEN}请输入您的密码:${NC}"
read -s USER_PASSWORD
echo ""

echo -e "${GREEN}请输入网络检测间隔(秒, 默认10秒):${NC}"
read CHECK_INTERVAL
CHECK_INTERVAL=${CHECK_INTERVAL:-10}

echo -e "${GREEN}请输入连续失败重试次数(默认3次):${NC}"
read MAX_RETRIES
MAX_RETRIES=${MAX_RETRIES:-3}

# 创建目录
echo -e "${YELLOW}[安装]${NC} 创建目录 $SCRIPT_DIR..."
mkdir -p $SCRIPT_DIR

# 下载 login.sh
echo -e "${YELLOW}[安装]${NC} 下载 login.sh..."
wget -q -O $SCRIPT_DIR/login.sh "$BASE_URL/login.sh"
if [ $? -ne 0 ]; then
    echo -e "${RED}[错误]${NC} login.sh 下载失败"
    exit 1
fi

# 下载 ping.sh
echo -e "${YELLOW}[安装]${NC} 下载 ping.sh..."
wget -q -O $SCRIPT_DIR/ping.sh "$BASE_URL/ping.sh"
if [ $? -ne 0 ]; then
    echo -e "${RED}[错误]${NC} ping.sh 下载失败"
    exit 1
fi

# 配置 login.sh 中的账号密码
echo -e "${YELLOW}[配置]${NC} 设置账号密码..."
sed -i "s/USER_ACCOUNT=\".*\"/USER_ACCOUNT=\"$USER_ACCOUNT\"/" $SCRIPT_DIR/login.sh
sed -i "s/USER_PASSWORD=\".*\"/USER_PASSWORD=\"$USER_PASSWORD\"/" $SCRIPT_DIR/login.sh

# 配置 ping.sh 中的检测参数
echo -e "${YELLOW}[配置]${NC} 设置检测参数..."
sed -i "s/SLEEP_SEC=.*/SLEEP_SEC=$CHECK_INTERVAL/" $SCRIPT_DIR/ping.sh
sed -i "s/PING_SUM=.*/PING_SUM=$MAX_RETRIES/" $SCRIPT_DIR/ping.sh

# 设置执行权限
chmod +x $SCRIPT_DIR/login.sh $SCRIPT_DIR/ping.sh

# 测试登录脚本
echo -e "${YELLOW}[测试]${NC} 测试登录脚本..."
LOGIN_RESULT=$($SCRIPT_DIR/login.sh 2>&1)
if echo "$LOGIN_RESULT" | grep -qi "认证成功\|成功\|success"; then
    echo -e "${GREEN}[成功]${NC} 登录测试通过！"
else
    echo -e "${YELLOW}[警告]${NC} 登录测试可能未成功，请手动检查: sh $SCRIPT_DIR/login.sh"
    echo "返回信息: $LOGIN_RESULT"
fi

# 设置 crontab
echo -e "${YELLOW}[配置]${NC} 设置 crontab 定时任务..."
grep -q "auto_login" /etc/crontabs/root || {
    echo "@reboot $SCRIPT_DIR/ping.sh" >> /etc/crontabs/root
    echo "* * * * * $SCRIPT_DIR/ping.sh" >> /etc/crontabs/root
}

# 重启 cron 服务
echo -e "${YELLOW}[配置]${NC} 重启 cron 服务..."
/etc/init.d/cron restart 2>/dev/null
/etc/init.d/cron enable 2>/dev/null

echo ""
echo "=============================================="
echo -e "${GREEN}  安装完成！${NC}"
echo "=============================================="
echo ""
echo "脚本位置: $SCRIPT_DIR"
echo "  - login.sh: 登录脚本"
echo "  - ping.sh:  网络检测脚本"
echo ""
echo "定时任务已设置:"
echo "  - 开机自启: @reboot $SCRIPT_DIR/ping.sh"
echo "  - 每分钟检测: * * * * * $SCRIPT_DIR/ping.sh"
echo ""
echo -e "${YELLOW}测试命令:${NC}"
echo "  sh $SCRIPT_DIR/login.sh   # 手动登录测试"
echo "  sh $SCRIPT_DIR/ping.sh    # 手动检测测试"
echo ""