# lara 1.2 简体中文版

这是对开源项目 [lara](https://github.com/rooootdev/lara) 1.2 版本的界面汉化，源码对应上游提交 `5908d0b09ea5e2f6f642bdab9fc101ea0b888765`。原有功能、内核漏洞利用逻辑与 AGPL-3.0 许可证均保持不变。

## 汉化范围

- 主界面、设置、文件管理器、MobileGestalt 编辑器、LaraJIT 设置向导、dirtyZero、密码主题、字体、经典工具等页面
- 弹窗标题与说明、错误/状态提示、菜单、选项显示名称
- 保留品牌名与技术术语（如 SpringBoard、MobileGestalt、dirtyZero、VarClean、LaraJIT、Helvetica、Apple Pencil 等）

## 内核缓存下载修复

原版 `libgrabkernel2.dylib` 通过 `libpartial` 使用 HTTP Range 从 Apple OTA 包中提取 kernelcache。部分 Apple CDN 节点的 HEAD 响应不包含 `Accept-Ranges` 头，但实际 Range 请求仍会返回 206，导致应用误报 `Server does not support range requests!`。

本版本已用上游 libgrabkernel2 / libpartial 源码重新构建 `lara/lib/libgrabkernel2.dylib`，移除了 libpartial 对 `Accept-Ranges` 响应头的强制检查，改为由后续 Range 请求的实际 206 响应判定。补丁见 `kcfix/partial-no-accept-ranges.patch`，验证程序见 `kcfix/partial_test.m`，可重现构建的工作流见 `.github/workflows/build-kcfix.yml`。该修复只影响内核缓存下载步骤，不改变翻译或其他功能。

## 文件管理器 VFS 修复

1.2 原版在切换到 VFS 后，文件管理器的缓存控制器仍按 SBX 读取；同时文件管理器的就绪条件错误地要求 VFS 和 SBX 同时可用，导致 VFS 模式下无法独立使用。本版本修正了 VFS/SBX/混合模式的就绪判断，并在模式切换时重建文件管理器根控制器。VFS 模式下的读取和写入都使用 VFS；混合模式仍为 SBX 读取、VFS 写入。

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
