//
//  EditorView.swift
//  lara
//
//  Created by ruter on 27.03.26.
//

// Most of the code is from Duy's SparseBox
// thank you @jurre111

import SwiftUI

struct EditorView: View {
    @ObservedObject private var mgr = laramgr.shared
    @State private var mg: NSMutableDictionary
    @State private var status: String?
    @State private var alert: String?
    @State private var valid: Bool = true
    
    private let path = "/var/containers/Shared/SystemGroup/systemgroup.com.apple.mobilegestaltcache/Library/Caches/com.apple.MobileGestalt.plist"
    private let ogmgurl: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        ogmgurl = docs.appendingPathComponent("ogmobilegestalt.plist")
        let sysurl = URL(fileURLWithPath: path)
        do {
            if !FileManager.default.fileExists(atPath: ogmgurl.path) {
                try FileManager.default.copyItem(at: sysurl, to: ogmgurl)
            }
            chmod(ogmgurl.path, 0o644)
            
            _mg = State(initialValue: try NSMutableDictionary(contentsOf: URL(fileURLWithPath: path), error: ()))
        } catch {
            _mg = State(initialValue: [:])
            _status = State(initialValue: "复制 MobileGestalt 失败：\(error)")
        }

    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Toggle("操作按钮（iOS 17+）", isOn: mgkeybinding(["cT44WE1EohiwRzhsZ8xEsw"]))
                    Toggle("允许安装 iPadOS App", isOn: mgkeybinding(["9MZ5AdH43csAUajl/dU+IQ"], type: [Int].self, default: [1], enable: [1, 2]))
                    Toggle("全天候显示（18.0+）", isOn: mgkeybinding(["j8/Omm6s1lsmTDFsXjsBfA", "2OOJf1VhaM7NxfRok3HbWQ"]))
                    // Toggle("Apple 智能", isOn: bindingForAppleIntelligence())
                    //    .disabled(requiresVersion(18))
                    Toggle("Apple Pencil", isOn: mgkeybinding(["yhHcB0iH0d1XzPO/CFd3ow"]))
                    Toggle("开机提示音", isOn: mgkeybinding(["QHxt+hGLaBPbQJbXiUJX3w"]))
                    Toggle("相机按钮（18.0rc+）", isOn: mgkeybinding(["CwvKxM2cEogD3p+HYgaW0Q", "oOV1jhJbdV3AddkcCg0AEA"]))
                    Toggle("充电上限（iOS 17+）", isOn: mgkeybinding(["37NVydb//GP/GrhuTN+exg"]))
                    Toggle("车祸检测（可能无效）", isOn: mgkeybinding(["HCzWusHQwZDea6nNhaKndw"]))
                    Toggle("灵动岛（17.4+，可能无效）", isOn: mgkeybinding(["YlEtTtHlNesRBMal1CqRaA"]))
                    // Toggle("Disable region restrictions", isOn: bindingForRegionRestriction())
                    Toggle("内部存储信息", isOn: mgkeybinding(["LBJfwOEzExRxzlAnSuI7eg"]))
                    // Toggle("Internal stuff", isOn: bindingForInternalStuff())
                    Toggle("安全研究设备", isOn: mgkeybinding(["XYlJKKkj2hztRP1NWWnhlw"]))
                    Toggle("所有 App 的 Metal HUD", isOn: mgkeybinding(["EqrsVvjcYDdxHBiQmGhAWw"]))
                    Toggle("台前调度（仅 iPad？）", isOn: mgkeybinding(["qeaj75wk3HF4DwQ8qbIi7g"]))
                } header: {
                    Text("MobileGestalt")
                } footer: {
                    Text("注意：某些调整可能无效或导致不稳定。\n警告：切勿启用你的设备不支持的功能。")
                }
                Section {
                    HStack {
                        Text("状态")
                        
                        Spacer()
                        
                        if valid {
                            Text("有效！")
                                .monospaced(true)
                                .foregroundColor(.green)
                        } else {
                            Text("无效。")
                                .monospaced(true)
                                .foregroundColor(.red)
                        }
                    }
                    
                    Button() {
                        apply()
                    } label: {
                        Text("应用修改后的 MobileGestalt")
                    }
                    .disabled(!valid)
                } header: {
                    Text("应用")
                } footer: {
                    Text("使用风险自负。")
                }
                
                HStack(alignment: .top) {
                    AsyncImage(url: URL(string: "https://github.com/jurre111.png")) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 40, height: 40)
                    .clipShape(Circle())
                    
                    VStack(alignment: .leading) {
                        Text("Jurre")
                            .font(.headline)
                        
                        Text("整个 EditorView。")
                            .font(.subheadline)
                            .foregroundColor(Color.secondary)
                    }
                    
                    Spacer()
                }
                .onTapGesture {
                    if let url = URL(string: "https://github.com/jurre111"),
                       UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.open(url)
                    }
                }
            }
            .navigationTitle("MobileGestalt")
            .alert("状态", isPresented: .constant(status != nil)) {
                Button("确定") { status = nil }
            } message: {
                Text(status ?? "")
            }
            .alert("完成", isPresented: .constant(alert != nil)) {
                Button("取消") { alert = nil }
                Button("注销") { mgr.respring() }
            } message: {
                Text(alert ?? "嗯…")
            }
            .onAppear(perform: load)
        }
    }
    
    private func validate(_ dict: NSMutableDictionary) -> Bool {
        guard let cacheExtra = dict["CacheExtra"] as? NSMutableDictionary else { return false }
        return !cacheExtra.allKeys.isEmpty
    }

    private func load() {
        do {
            mg = try NSMutableDictionary(contentsOf: URL(fileURLWithPath: path), error: ())
        } catch {
            status = "加载 MobileGestalt 失败"
        }
    }

    private func apply() {
        let fm = FileManager.default
        do {
            try mg.write(to: URL(fileURLWithPath: path))
            mgr.logmsg("wrote custom mbgestalt to \(path)")
            alert = "已应用修改后的 MobileGestalt，注销后查看更改。"
            return
        } catch {
            status = "写入 plist 失败：\(error.localizedDescription)"
            return
        }
    }
    
    private func mgkeybinding<T: Equatable>(_ keys: [String], type: T.Type = Int.self, default: T? = 0, enable: T? = 1) -> Binding<Bool> {
        guard let cachextra = mg["CacheExtra"] as? NSMutableDictionary else {
            return State(initialValue: false).projectedValue
        }
        
        return Binding(
            get: {
                if let value = cachextra[keys.first!] as? T?, let enable {
                    return value == enable
                }
                return false
            },
            set: { enabled in
                for key in keys {
                    if enabled {
                        cachextra[key] = enable
                    } else {
                        cachextra.removeObject(forKey: key)
                    }
                }
                
                valid = validate(mg)
            }
        )
    }
}
