# iOSBackport · Backport Check

实验性 RootHide 设置面板，依赖 PreferenceLoader。输入 App Store 数字 ID，选择地区并手动查询，向 Apple 的 iTunes Lookup API 提交应用 ID 和地区，比较商店最低版本与本机 iOS。默认示例为 Muse from Meta。

**它不会安装应用、改变系统版本或补齐新版 API。** 满足最低版本并不保证能够运行。尚未完成真机测试。

## 构建

Actions → Build Backport Check (RootHide) → Run workflow。使用 RootHide Theos 和 iPhoneOS 16.5 SDK，最低部署目标 16.0。成功后下载 Backport-RootHide 构建产物。安装前请确认包架构和越狱环境匹配。
