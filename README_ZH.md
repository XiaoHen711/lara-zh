# lara 1.2 简体中文版

这是对开源项目 [lara](https://github.com/rooootdev/lara) 1.2 版本的界面汉化，源码对应上游提交 `5908d0b09ea5e2f6f642bdab9fc101ea0b888765`。原有功能、内核漏洞利用逻辑与 AGPL-3.0 许可证均保持不变。

## 汉化范围

- 主界面、设置、文件管理器、MobileGestalt 编辑器、LaraJIT 设置向导、dirtyZero、密码主题、字体、经典工具等页面
- 弹窗标题与说明、错误/状态提示、菜单、选项显示名称
- 保留品牌名与技术术语（如 SpringBoard、MobileGestalt、dirtyZero、VarClean、LaraJIT、Helvetica、Apple Pencil 等）

## 构建

源码自带 GitHub Actions 工作流（`.github/workflows/build.yml`），在 `macos-15` runner 上使用 Xcode 16.4（iOS 18.5 SDK）以 Debug 配置构建未签名 IPA。原版 1.2 IPA 使用 Xcode 16.2 / iOS 18.2 SDK 构建；当前 runner 缺少与之匹配的 iOS 18.2 模拟器运行时，因此改用 16.4。构建完成后可从 Actions Artifacts 下载 `lara-1.2-zh-ipa`。

本机构建需要 macOS 与 Xcode 16.4（或具备匹配 iOS 模拟器运行时的 Xcode 16.2+）：

```bash
xcodebuild \
  -project lara.xcodeproj \
  -scheme lara \
  -configuration Debug \
  -sdk iphoneos \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  archive \
  -archivePath "$PWD/build/lara.xcarchive"
```

产出的 IPA 未签名，需要通过 TrollStore、AltStore/SideStore 或其他重签方式安装。功能支持范围与风险提示以原项目 README 为准。

## 许可证

本项目沿用原项目的 AGPL-3.0 许可证，详见 `LICENSE` 与 `lara/licenses/`。
