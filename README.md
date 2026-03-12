# PhotoDesktopWidget

macOS 桌面照片轮播应用，选择本地文件夹后自动循环播放其中照片。

## 下载与安装（推荐）

1. 打开 Releases 页面下载最新版本：
   - `https://github.com/lavendder/PhotoDesktopWidget/releases/latest`
2. 下载 `PhotoDesktopWidget-<version>.dmg`（或 `.zip`）。
3. 将 `PhotoDesktopWidget.app` 拖到 `/Applications` 后启动。

首次启动若看到“无法验证开发者”提示：
- 前往“系统设置 -> 隐私与安全性”，在底部点击“仍要打开”。

## 功能

- 选择本地文件夹，自动扫描 `jpg / jpeg / png / webp / gif / heic`
- 自动循环轮播，默认 5 秒切换
- 支持暂停 / 继续、上一张 / 下一张
- 淡入淡出切换动画
- 显示当前图片序号（如 `3 / 20`）
- 自动记住上次选择的文件夹和播放间隔

## 快捷键

| 快捷键 | 功能 |
|--------|------|
| ← | 上一张 |
| → | 下一张 |
| Space | 播放 / 暂停 |

## 环境要求（源码运行）

- macOS 13.0+
- Xcode 15.0+
- Swift 5.9+

## 在 Xcode 中运行

```bash
open PhotoDesktopWidget.xcodeproj
```

然后在 Xcode 中：
1. 选择运行目标为 `My Mac`
2. 点击运行或按 `Cmd + R`

## 发布到 GitHub（维护者）

### 1) 首次准备

- 确认仓库包含：`.gitignore`、`LICENSE`、`CHANGELOG.md`
- 确认本 README 中的 GitHub 用户名 `lavendder` 与你的仓库用户名一致
- 将 `LICENSE` 中的 `<YOUR_NAME>` 替换为你的名字或组织名

### 2) 打 tag 触发自动构建发布

仓库已包含 GitHub Actions 工作流：`.github/workflows/release.yml`。

```bash
git tag v1.0.0
git push origin v1.0.0
```

触发后会自动：
- 构建 `PhotoDesktopWidget.app`（未签名）
- 打包 `.zip` 与 `.dmg`
- 上传到对应 GitHub Release

### 3) 代码签名与公证（建议）

如果要给更多用户稳定分发，建议后续接入 Apple Developer 证书签名与 Notarization，减少“安全限制”弹窗。

## 手动打包 DMG

```bash
mkdir -p dmg_temp
cp -R /path/to/PhotoDesktopWidget.app dmg_temp/
ln -s /Applications dmg_temp/Applications

hdiutil create -volname "PhotoDesktopWidget" \
  -srcfolder dmg_temp \
  -ov -format UDZO \
  PhotoDesktopWidget.dmg

rm -rf dmg_temp
```

## 项目结构

```text
PhotoDesktopWidget/
├── .github/workflows/release.yml
├── PhotoDesktopWidget.xcodeproj/
├── PhotoDesktopWidget/
│   ├── PhotoDesktopWidgetApp.swift
│   ├── ContentView.swift
│   ├── PhotoPlayerViewModel.swift
│   ├── PhotoScanner.swift
│   ├── PhotoDesktopWidget.entitlements
│   └── Assets.xcassets/
├── CHANGELOG.md
├── LICENSE
└── README.md
```
