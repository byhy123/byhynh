# EasyNotepad

个人自用 iOS 工具，基于 DarkSword 内核读写的 Cyanide 重命名分支。

- 显示名 / 可执行名 / 进程名：EasyNotepad
- Bundle ID：com.easynotepad.app
- 支持：iOS/iPadOS 17.0–18.7.1、26.0–26.0.1；A19/M5 不支持
- 首次启动自动执行 kexploit（AutoRunKexploit 默认 YES）

## 构建（macOS + Xcode，或 GitHub Actions）

### Xcode
1. 打开 `EasyNotepad.xcodeproj`
2. Target `EasyNotepad` → Signing & Capabilities → Team 选择你自己的 Apple ID
3. 建议把 Bundle Identifier 改成你独有的反向域名
4. 选真机 Run；或 Product → Archive → Development 导出 IPA
5. 用 AltStore / SideStore / Sideloadly 安装

### 命令行（输出未签名 IPA）
```bash
chmod +x scripts/build.sh
./scripts/build.sh        # 产物 build/EasyNotepad.ipa
```
也可以 push 到 GitHub → Actions → Run workflow → 下载 artifact。

## 与上游的差异
- 全部 `Cyanide` 字样 → `EasyNotepad`
- Bundle ID / URL scheme → `com.easynotepad.app`
- App 图标、AccentColor 重新生成
- 上游链接与联系方式改为占位符
- Auto-run kexploit 默认开启
- 新 UI：两个底部标签（日志 / 设置）；设置页为截图样式（进程守护 / 权限管理 / 内核信息 / 设备信息 / 设备管理）

## 打包 IPA

### 本机（macOS + Xcode）
```bash
chmod +x scripts/build.sh
CONFIG=Release ./scripts/build.sh
# 产物: build/EasyNotepad-1.3.6.ipa（未签名），build/EasyNotepad.ipa -> 最新
```
然后用 Sideloadly / AltStore / SideStore 以你的 Apple ID 签名安装。

也可以在 Xcode 里：Product → Archive → Distribute App → Development → 导出已签名 IPA。

### 无 Mac：GitHub Actions
1. 把工程推送到 GitHub 仓库
2. Actions → Build EasyNotepad → Run workflow
3. 跑完下载 artifact `EasyNotepad-IPA`（未签名，自己签名安装）
