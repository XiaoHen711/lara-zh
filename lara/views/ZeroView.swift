//
//  ZeroView.swift
//  lara
//
//  Created by ruter on 28.03.26.
//

import SwiftUI

struct tweak: Identifiable {
    let id: String
    let name: String
    let path: [String]

    init(name: String, path: [String]) {
        self.name = name
        self.path = path
        self.id = name + "|" + path.joined(separator: "|")
    }
}

struct ZeroView: View {
    @ObservedObject var mgr: laramgr
    @AppStorage("selecteddata") private var selecteddata: Data = Data()
    @State private var selected: Set<String> = []

    let tweaks: [tweak] = [
        tweak(name: "Hide Dock Background", path: ["/System/Library/PrivateFrameworks/CoreMaterial.framework/dockDark.materialrecipe", "/System/Library/PrivateFrameworks/CoreMaterial.framework/dockLight.materialrecipe"]),
        tweak(name: "Clear Folder Backgrounds", path: ["/System/Library/PrivateFrameworks/SpringBoardHome.framework/folderDark.materialrecipe", "/System/Library/PrivateFrameworks/SpringBoardHome.framework/folderLight.materialrecipe"]),
        tweak(name: "Clear Widget Config BG", path: ["/System/Library/PrivateFrameworks/SpringBoardHome.framework/stackConfigurationBackground.materialrecipe", "/System/Library/PrivateFrameworks/SpringBoardHome.framework/stackConfigurationForeground.materialrecipe"]),
        tweak(name: "Clear App Library BG", path: ["/System/Library/PrivateFrameworks/SpringBoardHome.framework/coplanarLeadingTrailingBackgroundBlur.materialrecipe"]),
        tweak(name: "Clear Library Search BG", path: ["/System/Library/PrivateFrameworks/SpringBoardHome.framework/homeScreenOverlay.materialrecipe"]),
        tweak(name: "Clear Spotlight Background", path: ["/System/Library/PrivateFrameworks/SpringBoardHome.framework/knowledgeBackgroundDarkZoomed.descendantrecipe", "/System/Library/PrivateFrameworks/SpringBoardHome.framework/knowledgeBackgroundZoomed.descendantrecipe"]),
        tweak(name: "Hide Delete Icon", path: ["/System/Library/PrivateFrameworks/SpringBoardHome.framework/Assets.car"]),
        tweak(name: "Clear Passcode Background", path: ["/System/Library/PrivateFrameworks/CoverSheet.framework/dashBoardPasscodeBackground.materialrecipe"]),
        tweak(name: "Hide Lock Icon", path: ["/System/Library/PrivateFrameworks/SpringBoardUIServices.framework/lock@2x-812h.ca/main.caml", "/System/Library/PrivateFrameworks/SpringBoardUIServices.framework/lock@2x-896h.ca/main.caml", "/System/Library/PrivateFrameworks/SpringBoardUIServices.framework/lock@3x-812h.ca/main.caml", "/System/Library/PrivateFrameworks/SpringBoardUIServices.framework/lock@3x-896h.ca/main.caml", "/System/Library/PrivateFrameworks/SpringBoardUIServices.framework/lock@3x-d73.ca/main.caml"]),
        tweak(name: "Hide Quick Action Icons", path: ["/System/Library/PrivateFrameworks/CoverSheet.framework/Assets.car"]),
        tweak(name: "Hide Large Battery Icon", path: ["/System/Library/PrivateFrameworks/CoverSheet.framework/Assets.car"]),
        tweak(name: "Clear Notification & Widget BGs", path: ["/System/Library/PrivateFrameworks/CoreMaterial.framework/platterStrokeLight.visualstyleset", "/System/Library/PrivateFrameworks/CoreMaterial.framework/platterStrokeDark.visualstyleset", "/System/Library/PrivateFrameworks/CoreMaterial.framework/plattersDark.materialrecipe", "/System/Library/PrivateFrameworks/CoreMaterial.framework/platters.materialrecipe", "/System/Library/PrivateFrameworks/UserNotificationsUIKit.framework/stackDimmingLight.visualstyleset", "/System/Library/PrivateFrameworks/UserNotificationsUIKit.framework/stackDimmingDark.visualstyleset"]),
        tweak(name: "Blue Notifcation Shadows", path: ["/System/Library/PrivateFrameworks/PlatterKit.framework/platterVibrantShadowLight.visualstyleset", "/System/Library/PrivateFrameworks/PlatterKit.framework/platterVibrantShadowDark.visualstyleset"]),
        tweak(name: "Clear Touch & Alert Backgrounds", path: ["/System/Library/PrivateFrameworks/CoreMaterial.framework/platformContentDark.materialrecipe", "/System/Library/PrivateFrameworks/CoreMaterial.framework/platformContentLight.materialrecipe"]),
        tweak(name: "Hide Home Bar", path: ["/System/Library/PrivateFrameworks/MaterialKit.framework/Assets.car"]),
        tweak(name: "Remove Glassy Overlays", path: ["/System/Library/PrivateFrameworks/CoreMaterial.framework/platformChromeDark.materialrecipe", "/System/Library/PrivateFrameworks/CoreMaterial.framework/platformChromeLight.materialrecipe"]),
        tweak(name: "Clear App Switcher", path: ["/System/Library/PrivateFrameworks/SpringBoard.framework/homeScreenBackdrop-application.materialrecipe", "/System/Library/PrivateFrameworks/SpringBoard.framework/homeScreenBackdrop-switcher.materialrecipe"]),
        tweak(name: "Enable Helvetica Font", path: ["/System/Library/Fonts/Core/SFUI.ttf"]),
        tweak(name: "Enable Helvetica Font ", path: ["/System/Library/Fonts/CoreUI/SFUI.ttf"]),
        tweak(name: "Disable Emojis", path: ["/System/Library/Fonts/CoreAddition/AppleColorEmoji-160px.ttc"]),
        tweak(name: "Hide Ringer Icon", path: ["/System/Library/PrivateFrameworks/SpringBoard.framework/Ringer-Leading-D73.ca/main.caml"]),
        tweak(name: "Hide Tethering Icon", path: ["/System/Library/PrivateFrameworks/SpringBoard.framework/Tethering-D73.ca/main.caml"]),
        tweak(name: "Clear CC Modules", path: ["/System/Library/PrivateFrameworks/CoreMaterial.framework/modulesSheer.descendantrecipe", "/System/Library/ControlCenter/Bundles/FocusUIModule.bundle/Info.plist"]),
        tweak(name: "Disable Slider Icons ", path: ["/System/Library/ControlCenter/Bundles/DisplayModule.bundle/Brightness.ca/index.xml", "/System/Library/PrivateFrameworks/MediaControls.framework/Volume.ca/index.xml"]),
        tweak(name: "Disable Slider Icons", path: ["/System/Library/ControlCenter/Bundles/DisplayModule.bundle/Brightness.ca/index.xml", "/System/Library/PrivateFrameworks/MediaControls.framework/VolumeSemibold.ca/index.xml"]),
        tweak(name: "Hide Player Buttons", path: ["/System/Library/PrivateFrameworks/MediaControls.framework/PlayPauseStop.ca/index.xml", "/System/Library/PrivateFrameworks/MediaControls.framework/ForwardBackward.ca/index.xml"]),
        tweak(name: "Hide DND Icon", path: ["/System/Library/PrivateFrameworks/FocusUI.framework/dnd_cg_02.ca/main.caml"]),
        tweak(name: "Hide WiFi & Bluetooth Icons", path: ["/System/Library/ControlCenter/Bundles/ConnectivityModule.bundle/Bluetooth.ca/index.xml", "/System/Library/ControlCenter/Bundles/ConnectivityModule.bundle/WiFi.ca/index.xml"]),
        tweak(name: "Disable Screen Mirroring Module", path: ["/System/Library/ControlCenter/Bundles/AirPlayMirroringModule.bundle/Info.plist"]),
        tweak(name: "Disable Orientation Lock Module", path: ["/System/Library/ControlCenter/Bundles/OrientationLockModule.bundle/Info.plist"]),
        tweak(name: "Disable Focus Module", path: ["/System/Library/ControlCenter/Bundles/FocusUIModule.bundle/Info.plist"]),
        tweak(name: "Disable AirDrop Ping", path: ["/System/Library/Audio/UISounds/Modern/airdrop_invite.cat"]),
        tweak(name: "Disable Charge Sound", path: ["/System/Library/Audio/UISounds/connect_power.caf"]),
        tweak(name: "Disable Low Battery Sound", path: ["/System/Library/Audio/UISounds/low_power.caf"]),
        tweak(name: "Disable Payment Sounds", path: ["/System/Library/Audio/UISounds/payment_success.caf", "/System/Library/Audio/UISounds/payment_failure.caf"]),
        tweak(name: "Disable Dialing Sounds", path: ["/System/Library/Audio/UISounds/nano/dtmf-0.caf", "/System/Library/Audio/UISounds/nano/dtmf-1.caf", "/System/Library/Audio/UISounds/nano/dtmf-2.caf", "/System/Library/Audio/UISounds/nano/dtmf-3.caf", "/System/Library/Audio/UISounds/nano/dtmf-4.caf", "/System/Library/Audio/UISounds/nano/dtmf-5.caf", "/System/Library/Audio/UISounds/nano/dtmf-6.caf", "/System/Library/Audio/UISounds/nano/dtmf-7.caf", "/System/Library/Audio/UISounds/nano/dtmf-8.caf", "/System/Library/Audio/UISounds/nano/dtmf-9.caf", "/System/Library/Audio/UISounds/nano/dtmf-pound.caf", "/System/Library/Audio/UISounds/nano/dtmf-star.caf"]),
        tweak(name: "Remove CC Background", path: ["/System/Library/PrivateFrameworks/CoreMaterial.framework/modulesBackground.materialrecipe"]),
        tweak(name: "Disable ALL Banners", path: ["/System/Library/PrivateFrameworks/SpringBoard.framework/BannersAuthorizedBundleIDs.plist"]),
        tweak(name: "Disable ALL Accent Colors", path: ["/System/Library/PrivateFrameworks/CoreUI.framework/DesignLibrary-iOS.bundle/iOSRepositories/DarkStandard.car"]),
        tweak(name: "Break System Font", path: ["/System/Library/Fonts/Core/SFUI.ttf", "/System/Library/Fonts/Core/Helvetica.ttc"]),
        tweak(name: "Break Clock Font", path: ["/System/Library/Fonts/Core/ADTNumeric.ttc"]),
        tweak(name: "Break SpringBoard Labels", path: ["/System/Library/PrivateFrameworks/SpringBoardUIServices.framework/SpringBoardUIServices.loctable", "/System/Library/PrivateFrameworks/SpringBoardHome.framework/SpringBoardHome.loctable", "/System/Library/CoreServices/SpringBoard.app/SpringBoard.loctable"]),
        tweak(name: "Break Settings Labels", path: ["/System/Library/PrivateFrameworks/Settings/SoundsAndHapticsSettings.framework/Sounds.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/ColorSchedule.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/ColorTemperature.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/DeviceAppearanceSchedule.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/Display.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/ExternalDisplays.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/FineTune.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/LargeFontsSettings.loctable", "/System/Library/PrivateFrameworks/Settings/DisplayAndBrightnessSettings.framework/Magnify.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/About.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/AutomaticContentDownload.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/BackupAlert.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/BackupInfo.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Date & Time.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/General.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/HomeButton-sshb.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Localizable.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/LOTX.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Matter.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/ModelNames.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Nfc.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Nfc.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Pointers.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Reset-Simulator.loctable", "/System/Library/PrivateFrameworks/Settings/GeneralSettingsUI.framework/Reset.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Privacy.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Almanac-ALMANAC.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/AppleAdvertising.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/AppReport.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Dim-Sum.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Localizable.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Location Services.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/LocationServicesPrivacy.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/LockdownMode.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Privacy.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Restrictions.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Safety.loctable", "/System/Library/PrivateFrameworks/Settings/PrivacySettingsUI.framework/Trackers.loctable", "System/Library/PrivateFrameworks/SettingsFoundation.framework/CountryOfOriginAssembledIn.loctable"])
    ]

    private let tweakDisplayNames: [String: String] = [
        "Hide Dock Background": "隐藏程序坞背景",
        "Clear Folder Backgrounds": "清除文件夹背景",
        "Clear Widget Config BG": "清除小组件配置背景",
        "Clear App Library BG": "清除 App 资源库背景",
        "Clear Library Search BG": "清除资源库搜索背景",
        "Clear Spotlight Background": "清除聚焦搜索背景",
        "Hide Delete Icon": "隐藏删除图标",
        "Clear Passcode Background": "清除密码界面背景",
        "Hide Lock Icon": "隐藏锁定图标",
        "Hide Quick Action Icons": "隐藏快捷操作图标",
        "Hide Large Battery Icon": "隐藏大号电池图标",
        "Clear Notification & Widget BGs": "清除通知与小组件背景",
        "Blue Notifcation Shadows": "蓝色通知阴影",
        "Clear Touch & Alert Backgrounds": "清除触控与提醒背景",
        "Hide Home Bar": "隐藏主屏幕横条",
        "Remove Glassy Overlays": "移除玻璃质感覆盖层",
        "Clear App Switcher": "清除 App 切换器背景",
        "Enable Helvetica Font": "启用 Helvetica 字体",
        "Enable Helvetica Font ": "启用 Helvetica 字体",
        "Disable Emojis": "禁用表情符号",
        "Hide Ringer Icon": "隐藏静音图标",
        "Hide Tethering Icon": "隐藏个人热点图标",
        "Clear CC Modules": "清除控制中心模块背景",
        "Disable Slider Icons ": "禁用滑块图标",
        "Disable Slider Icons": "禁用滑块图标",
        "Hide Player Buttons": "隐藏播放控制按钮",
        "Hide DND Icon": "隐藏勿扰模式图标",
        "Hide WiFi & Bluetooth Icons": "隐藏 Wi-Fi 与蓝牙图标",
        "Disable Screen Mirroring Module": "禁用屏幕镜像模块",
        "Disable Orientation Lock Module": "禁用方向锁定模块",
        "Disable Focus Module": "禁用专注模式模块",
        "Disable AirDrop Ping": "禁用隔空投送提示音",
        "Disable Charge Sound": "禁用充电提示音",
        "Disable Low Battery Sound": "禁用低电量提示音",
        "Disable Payment Sounds": "禁用支付提示音",
        "Disable Dialing Sounds": "禁用拨号按键音",
        "Remove CC Background": "移除控制中心背景",
        "Disable ALL Banners": "禁用所有横幅通知",
        "Disable ALL Accent Colors": "禁用所有强调色",
        "Break System Font": "破坏系统字体",
        "Break Clock Font": "破坏时钟字体",
        "Break SpringBoard Labels": "破坏 SpringBoard 标签",
        "Break Settings Labels": "破坏设置标签",
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(tweaks) { tweak in
                        HStack {
                            Text(tweakDisplayNames[tweak.name] ?? tweak.name)
                            Spacer()
                            Image(systemName: selected.contains(tweak.id) ? "circle.fill" : "circle")
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            select(tweak: tweak)
                        }
                    }
                } footer: {
                    Text("非常感谢 [jailbreak.party](https://github.com/jailbreakdotparty/dirtyZero)！\n注意：目前很多调整项无法使用，可能会在未来的更新中修复。")
                }
            }
            .navigationTitle("DirtyZero")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("应用") {
                        apply()
                    }
                }
            }
            .onAppear {
                if let decoded = try? JSONDecoder().decode([String].self, from: selecteddata) {
                    selected = Set(decoded)
                }
            }
        }
    }
    
    func select(tweak: tweak) {
        if selected.contains(tweak.id) {
            selected.remove(tweak.id)
        } else {
            selected.insert(tweak.id)
        }
        
        selecteddata = (try? JSONEncoder().encode(Array(selected))) ?? Data()
    }

    func apply() {
        for tweak in tweaks where selected.contains(tweak.id) {
            for path in tweak.path {
                mgr.vfszeropage(at: path)
            }
        }
    }
}
