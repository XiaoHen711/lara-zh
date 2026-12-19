//
//  ContentView.swift
//  lara
//
//  Created by ruter on 23.03.26.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @AppStorage("showfmintabs") private var showfmintabs: Bool = true
    @ObservedObject private var mgr = laramgr.shared
    @State private var hasoffsets = haskernproc()
    @State private var showsettings = false
    @State private var selectedmethod: method = .hybrid
    
    var body: some View {
        NavigationStack {
            List {
                if !hasoffsets {
                    Section("初始设置") {
                        Text("缺少内核缓存偏移量。请在设置中下载。")
                            .foregroundColor(.secondary)
                        Button("打开设置") {
                            showsettings = true
                        }
                    }
                } else {
                    Section {
                        Button {
                            offsets_init()
                            mgr.run()
                        } label: {
                            if mgr.dsrunning {
                                HStack {
                                    ProgressView(value: mgr.dsprogress)
                                        .progressViewStyle(.circular)
                                        .frame(width: 18, height: 18)
                                    Text("运行中...")
                                    Spacer()
                                    Text("\(Int(mgr.dsprogress * 100))%")
                                }
                            } else {
                                if mgr.dsready {
                                    HStack {
                                        Text("已运行漏洞利用")
                                        Spacer()
                                        Image(systemName: "checkmark.circle")
                                            .foregroundColor(.green)
                                    }
                                } else if mgr.dsattempted && mgr.dsfailed {
                                    HStack {
                                        Text("漏洞利用失败")
                                        Spacer()
                                        Image(systemName: "xmark.circle")
                                            .foregroundColor(.red)
                                    }
                                } else {
                                    Text("运行漏洞利用")
                                }
                            }
                        }
                        .disabled(mgr.dsrunning)
                        .disabled(mgr.dsready)
                        
                        HStack {
                            Text("内核进程：")
                            Spacer()
                            Text(String(format: "0x%llx", getrootvnode()))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("根 vnode：")
                            Spacer()
                            Text(String(format: "0x%llx", getkernproc()))
                                .font(.system(.body, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                        
                        if mgr.dsready {
                            HStack {
                                Text("内核基址：")
                                Spacer()
                                Text(String(format: "0x%llx", mgr.kernbase))
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                            
                            HStack {
                                Text("内核偏移：")
                                Spacer()
                                Text(String(format: "0x%llx", mgr.kernslide))
                                    .font(.system(.body, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                        }
                    } header: {
                        Text("内核读写")
                    } footer: {
                        if g_isunsupported {
                            Text("你的设备或安装方式可能不受支持。")
                        }
                    }

                    Section {
                        if selectedmethod == .vfs {
                            Button {
                                mgr.vfsinit()
                            } label: {
                                if mgr.vfsrunning {
                                    HStack {
                                        ProgressView(value: mgr.vfsprogress)
                                            .progressViewStyle(.circular)
                                            .frame(width: 18, height: 18)
                                        Text("正在初始化 VFS...")
                                        Spacer()
                                        Text("\(Int(mgr.vfsprogress * 100))%")
                                    }
                                } else if !mgr.vfsready {
                                    if mgr.vfsattempted && mgr.vfsfailed {
                                        HStack {
                                            Text("VFS 初始化失败")
                                            Spacer()
                                            Image(systemName: "xmark.circle")
                                                .foregroundColor(.red)
                                        }
                                    } else {
                                        Text("初始化 VFS")
                                    }
                                } else {
                                    HStack {
                                        Text("VFS 已初始化")
                                        Spacer()
                                        Image(systemName: "checkmark.circle")
                                            .foregroundColor(.green)
                                    }
                                }
                            }
                            .disabled(!mgr.dsready || mgr.vfsready || mgr.vfsrunning)
                            
                            if mgr.vfsready {
                                NavigationLink("字体覆盖") {
                                    FontPicker(mgr: mgr)
                                }

                                NavigationLink("卡片覆盖") {
                                    CardView()
                                }
                                
                                NavigationLink("自定义覆盖") {
                                    CustomView(mgr: mgr)
                                }
                                
                                NavigationLink("DirtyZero（已失效）") {
                                    ZeroView(mgr: mgr)
                                }
                                
                                if !showfmintabs {
                                    NavigationLink("文件管理器") {
                                        SantanderView(startPath: "/")
                                    }
                                }
                            }
                        } else if selectedmethod == .sbx {
                            Button {
                                mgr.sbxescape()
                                // mgr.sbxelevate()
                            } label: {
                                if mgr.sbxrunning {
                                    HStack {
                                        ProgressView()
                                            .progressViewStyle(.circular)
                                            .frame(width: 18, height: 18)
                                        Text("正在逃逸沙盒...")
                                    }
                                } else if !mgr.sbxready {
                                    if mgr.sbxattempted && mgr.sbxfailed {
                                        HStack {
                                            Text("沙盒逃逸失败")
                                            Spacer()
                                            Image(systemName: "xmark.circle")
                                                .foregroundColor(.red)
                                        }
                                    } else {
                                        Text("逃逸沙盒")
                                    }
                                } else {
                                    HStack {
                                        Text("沙盒已逃逸")
                                        Spacer()
                                        Image(systemName: "checkmark.circle")
                                            .foregroundColor(.green)
                                    }
                                }
                            }
                            .disabled(!mgr.dsready || mgr.sbxready || mgr.sbxrunning)
                            
                            if mgr.sbxready {
                                if !showfmintabs {
                                    NavigationLink("文件管理器") {
                                        SantanderView(startPath: "/")
                                    }
                                }

                                NavigationLink("卡片覆盖") {
                                    CardView()
                                }
                                
                                NavigationLink("三 App 限制绕过（可能失效）") {
                                    AppsView(mgr: mgr)
                                }
                                
                                NavigationLink("解除黑名单（可能失效）") {
                                    WhitelistView()
                                }
                                
                                if 1 == 2 {
                                    NavigationLink("MobileGestalt") {
                                        EditorView()
                                    }
                                    
                                    NavigationLink("密码主题") {
                                        PasscodeView(mgr: mgr)
                                    }
                                }
                            }
                        } else {
                            if !mgr.sbxattempted {
                                Button {
                                    mgr.sbxescape()
                                } label: {
                                    if mgr.sbxrunning {
                                        HStack {
                                            ProgressView()
                                                .progressViewStyle(.circular)
                                                .frame(width: 18, height: 18)
                                            Text("正在逃逸沙盒...")
                                        }
                                    } else if !mgr.sbxready {
                                        if mgr.sbxattempted && mgr.sbxfailed {
                                            HStack {
                                                Text("沙盒逃逸失败")
                                                Spacer()
                                                Image(systemName: "xmark.circle")
                                                    .foregroundColor(.red)
                                            }
                                        } else {
                                            Text("逃逸沙盒")
                                        }
                                    } else {
                                        HStack {
                                            Text("沙盒已逃逸")
                                            Spacer()
                                            Image(systemName: "checkmark.circle")
                                                .foregroundColor(.green)
                                        }
                                    }
                                }
                                .disabled(!mgr.dsready || mgr.sbxready || mgr.sbxrunning)
                            } else {
                                Button {
                                    mgr.vfsinit()
                                } label: {
                                    if mgr.vfsrunning {
                                        HStack {
                                            ProgressView(value: mgr.vfsprogress)
                                                .progressViewStyle(.circular)
                                                .frame(width: 18, height: 18)
                                            Text("正在初始化 VFS...")
                                            Spacer()
                                            Text("\(Int(mgr.vfsprogress * 100))%")
                                        }
                                    } else if !mgr.vfsready {
                                        if mgr.vfsattempted && mgr.vfsfailed {
                                            HStack {
                                                Text("VFS 初始化失败")
                                                Spacer()
                                                Image(systemName: "xmark.circle")
                                                    .foregroundColor(.red)
                                            }
                                        } else {
                                            Text("初始化 VFS")
                                        }
                                    } else {
                                        HStack {
                                            Text("混合模式已初始化")
                                            Spacer()
                                            Image(systemName: "checkmark.circle")
                                                .foregroundColor(.green)
                                        }
                                    }
                                }
                                .disabled(!mgr.dsready || mgr.vfsready || mgr.vfsrunning)
                            }
                            
                            if mgr.vfsready && mgr.sbxready {
                                if !showfmintabs {
                                    NavigationLink("文件管理器") {
                                        SantanderView(startPath: "/")
                                    }
                                }
                                
                                NavigationLink("字体覆盖") {
                                    FontPicker(mgr: mgr)
                                }

                                NavigationLink("卡片覆盖") {
                                    CardView()
                                }
                                
                                NavigationLink("自定义覆盖") {
                                    CustomView(mgr: mgr)
                                }
                                
                                NavigationLink("MobileGestalt") {
                                    EditorView()
                                }
                                
                                NavigationLink("白名单") {
                                    WhitelistView()
                                }
                                
                                NavigationLink("DirtyZero") {
                                    ZeroView(mgr: mgr)
                                }
                                
                                if 1 == 2 {
                                    NavigationLink("密码主题") {
                                        PasscodeView(mgr: mgr)
                                    }
                                    
                                    NavigationLink("三 App 限制绕过（可能失效）") {
                                        AppsView(mgr: mgr)
                                    }
                                }
                            }
                        }
                    } header: {
                        Text(selectedmethod == .vfs ? "虚拟文件系统" : (selectedmethod == .sbx ? "沙盒逃逸" : "混合模式（SBX + VFS）"))
                    } footer: {
                        if selectedmethod == .sbx {
                            Text("字体覆盖仅在 VFS 或混合模式下可用。（设置 -> 方式 -> VFS/混合）")
                        }
                    }
                    
                    Section {
                        if mgr.dsready {
                            NavigationLink("工具") {
                                ToolsView()
                            }
                        }
                        
                        if #unavailable(iOS 18.2) {
                            Button("注销") {
                                mgr.respring()
                            }
                        }
                        
                        Button("触发崩溃") {
                            mgr.panic()
                        }
                        .disabled(!mgr.dsready)
                    } header: {
                        Text("其他")
                    }
                }
                
            }
            .navigationTitle("lara")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showsettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                }
            }
        }
        .sheet(isPresented: $showsettings) {
            SettingsView(hasoffsets: $hasoffsets)
        }
        .onAppear {
            refreshSelectedMethod()
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            refreshSelectedMethod()
        }
    }

    private func refreshSelectedMethod() {
        if let raw = UserDefaults.standard.string(forKey: "selectedmethod"),
           let m = method(rawValue: raw) {
            selectedmethod = m
        }
    }
}
