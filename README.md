

# GDUFE OpenWrt 校园网自动登录

## 简介

本项目提供了一个用于 **广东财经大学** 校园网（哆点Drcom认证系统）的 OpenWrt 自动登录脚本。它能够：

1. **自动登录**：在路由器启动或网络断开时，自动执行 Web 认证。
2. **断网检测与重连**：定期检查网络连通性，一旦发现网络中断，自动重新登录。

本脚本参考了 [HeZzz 的文章](https://www.hezi.space/posts/%E5%85%B3%E4%BA%8Eopenwrt%E8%B7%AF%E7%94%B1%E5%99%A8%E5%8F%8A%E5%93%86%E7%82%B9drcom%E6%A0%A1%E5%9B%AD%E7%BD%91web%E8%87%AA%E5%8A%A8%E7%99%BB%E5%BD%95/)，并整合了检测与登录逻辑，实现了“一键部署”。

## ⚠️ 重要声明

> **本项目目前（2026年4月）验证能正常运行**
> 
> **本项目不会维护，未来如果校园网认证环境发生变化，本人不会修复。**
> 
> **请不要提 Issue 要求适配新的校园网环境。**
> 
> 如果你发现本项目无法使用，欢迎 Fork 并自行修改，或参考 [HeZzz 的文章](https://www.hezi.space/posts/%E5%85%B3%E4%BA%8Eopenwrt%E8%B7%AF%E7%94%B1%E5%99%A8%E5%8F%8A%E5%93%86%E7%82%B9drcom%E6%A0%A1%E5%9B%AD%E7%BD%91web%E8%87%AA%E5%8A%A8%E7%99%BB%E5%BD%95/) 自行抓包适配。

## 前提条件

1. 一台已刷入 **OpenWrt** 固件的路由器。
2. OpenWrt 已连接至校园网接口（通常是 WAN 口）。
3. 拥有路由器的 **SSH** 访问权限。
4. 确保 `curl` 已安装。如果未安装，请先通过 SSH 执行：
   
   ```bash
   opkg update
   opkg install curl
   ```

## 安装说明

执行安装脚本后，您需要输入以下信息：

1. **学号**：你的校园网账号
2. **密码**：你的校园网密码（输入时不显示）
3. **检测间隔**：网络检测的频率（秒，默认10秒）
4. **重试次数**：连续检测失败多少次后执行登录（默认3次）

### 示例

```
========================================
  广东财经大学 OpenWrt 校园网自动登录
  一键安装脚本
========================================
请输入您的学号: 2020123456
请输入您的密码: 一般是身份证后6位
请输入网络检测间隔(秒, 默认10秒): 10
请输入连续失败重试次数(默认3次): 3
```

## 手动安装（如果需要）

如果你希望手动配置，也可以按以下步骤操作：

```bash
# 1. 连接到路由器
ssh root@192.168.1.1

# 2. 创建目录并进入
mkdir -p /root/auto_login && cd /root/auto_login

# 3. 下载脚本
wget https://raw.githubusercontent.com/Jeoitim/gdufe-campus-network-auto-login/main/login.sh
wget https://raw.githubusercontent.com/Jeoitim/gdufe-campus-network-auto-login/main/ping.sh

# 4. 修改权限
chmod +x login.sh ping.sh

# 5. 编辑 login.sh，修改账号密码
vi login.sh
# 将 USER_ACCOUNT 和 USER_PASSWORD 改为你的信息

# 6. 设置 crontab
echo "@reboot /root/auto_login/ping.sh" >> /etc/crontabs/root
echo "* * * * * /root/auto_login/ping.sh" >> /etc/crontabs/root
/etc/init.d/cron restart
```

## 文件说明

| 文件                      | 说明                      |
| ----------------------- | ----------------------- |
| `login.sh`              | 登录脚本，发送 HTTP 请求进行校园网认证  |
| `ping.sh`               | 网络检测脚本，检测断网并调用 login.sh |
| `auto_login_install.sh` | 一键安装脚本，自动配置所有文件和定时任务    |

## 如何抓取登录请求？

如果你所在的学校不是广东财经大学，或认证页面地址不同，可以参考以下步骤抓取 cURL 命令：

1. 用浏览器打开校园网登录页面
2. 按 F12 打开开发者工具，切换到「网络」(Network) 标签
3. 输入账号密码点击登录
4. 在请求列表中找到包含 `login` 的请求
5. 右键 → 复制 → 复制为 cURL (bash)
6. 将复制的命令替换 `login.sh` 中的 `curl` 部分

## 常见问题

**Q: 如何验证脚本是否正常运行？**

```bash
# 查看 cron 日志
logread | grep auto_login
```

**Q: 如何修改账号密码？**

```bash
vi /root/auto_login/login.sh
# 修改 USER_ACCOUNT 和 USER_PASSWORD 的值
```

**Q: 如何卸载？**

```bash
# 删除脚本文件
rm -rf /root/auto_login
# 从 crontab 中移除相关任务
sed -i '/auto_login/d' /etc/crontabs/root
/etc/init.d/cron restart
```

## 许可证

MIT License

## 致谢

- [HeZzz 的文章](https://www.hezi.space/posts/%E5%85%B3%E4%BA%8Eopenwrt%E8%B7%AF%E7%94%B1%E5%99%A8%E5%8F%8A%E5%93%86%E7%82%B9drcom%E6%A0%A1%E5%9B%AD%E7%BD%91web%E8%87%AA%E5%8A%A8%E7%99%BB%E5%BD%95/) 提供的技术思路
