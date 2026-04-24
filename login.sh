#!/bin/sh

# 用户账户和密码（广财不需添加运营商后缀）
USER_ACCOUNT="23251201111"
USER_PASSWORD="11204111"

# 发送登录请求
curl "http://100.64.13.17:801/eportal/?" \
-G \
--data-urlencode "c=Portal" \
--data-urlencode "a=login" \
--data-urlencode "login_method=1" \
--data-urlencode "user_account=${USER_ACCOUNT}" \
--data-urlencode "user_password=${USER_PASSWORD}"