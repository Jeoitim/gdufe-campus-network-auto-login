#!/bin/sh

# 配置参数
PING_SUM=3                          # 连续检测失败次数阈值
SLEEP_SEC=10                        # 每次检测间隔（秒）
REBOOT_CNT=3                        # 保留参数（可忽略）
cnt=0
reboot_cnt=1

# 网络检测循环
while :
do
    ping -c 1 -W 1 www.baidu.com > /dev/null
    ret=$?

    ping -c 1 -W 1 www.bilibili.com > /dev/null
    ret2=$?

    if [[ $ret -eq 0 || $ret2 -eq 0 ]]
    then
        echo -e 'network is ok\r'
        exit
    else
        cnt=`expr $cnt + 1`
        printf '-> [%d/%d] Network maybe disconnected, checking again after %d seconds!\r\n' $cnt $PING_SUM $SLEEP_SEC

        if [ $cnt == $PING_SUM ]
        then
            echo 'try to re curl'
            echo 'ifup wan!!!'
            sleep 5
            sh /root/auto_login/login.sh
        fi
    fi
    sleep $SLEEP_SEC
done