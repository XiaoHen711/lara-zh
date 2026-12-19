//
//  ToolsView.swift
//  lara
//
//  Created by ruter on 04.04.26.
//

import SwiftUI

struct ToolsView: View {
    @ObservedObject private var mgr = laramgr.shared
    @State private var isaslr: Bool = aslrstate
    @State var showtoken: Bool = false
    @AppStorage("token") var token: String?
    @State private var uid: uid_t = getuid()
    @State private var pid: pid_t = getpid()
    
    var body: some View {
        List {
            if !mgr.dsready {
                Section {
                    Text("内核读写尚未就绪，请先运行漏洞利用。")
                        .foregroundColor(.secondary)
                } header: {
                    Text("状态")
                }
            }

            Section {
                HStack {
                    Text("ASLR：")
                    
                    Spacer()
                    
                    Text(isaslr ? "已启用" : "已禁用")
                        .foregroundColor(isaslr ? Color.red : Color.green)
                        .monospaced()
                    
                    Button {
                        isaslr = aslrstate
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                
                Button {
                    toggleaslr()
                    isaslr = aslrstate
                } label: {
                    Text("切换 ASLR")
                }
            } header: {
                Text("ASLR")
            } footer: {
                Text("地址空间布局随机化。启用后可能导致 lara 无法正常工作。")
            }
            
            
            if 1 == 2 {
                Section {
                    NavigationLink("LaraJIT") {
                        JitView()
                    }
                    .disabled(!mgr.sbxready)
                } header: {
                    Text("工具")
                }
            }
            
            Section {
                Button {
                    globallogger.log(String(format: "0x%llx",procbyname("springboard")))
                    // killproc("springboard")
                } label: {
                    Text("注销（可能已失效）")
                }
                
                HStack {
                    Text("当前进程：")
                    Spacer()
                    Text(mgr.dsready ? String(format: "0x%llx", ds_get_our_proc()) : "不可用")
                        .foregroundColor(.secondary)
                        .monospaced()
                }
                
                HStack {
                    Text("当前任务：")
                    Spacer()
                    Text(mgr.dsready ? String(format: "0x%llx", ds_get_our_task()) : "不可用")
                        .foregroundColor(.secondary)
                        .monospaced()
                }
                
                HStack {
                    Text("UID：")

                    Spacer()

                    Text("\(uid)")
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.secondary)

                    Button {
                        uid = getuid()
                        print(uid)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }

                HStack {
                    Text("PID：")

                    Spacer()

                    Text("\(pid)")
                        .font(.system(.body, design: .monospaced))
                        .foregroundColor(.secondary)

                    Button {
                        pid = getpid()
                        print(pid)
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            } header: {
                Text("进程")
            }

            Section {
                HStack {
                    if showtoken {
                        Text(mgr.sbxready ? "tkn" : "无已保存令牌。")
                            .foregroundColor(.secondary)
                            .monospaced()
                            .lineLimit(nil)
                    } else {
                        if let token = token, !token.isEmpty {
                            SecureField("", text: .constant(token))
                                .textFieldStyle(.plain)
                                .disabled(true)
                                .allowsHitTesting(false)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        } else {
                            Text("无已保存令牌。")
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                    }
                    
                    Spacer()
                    
                    Button {
                        UIPasteboard.general.string = token ?? ""
                    } label: {
                        Image(systemName: "doc.on.doc")
                    }
                }
                .contextMenu {
                    if token != nil {
                        Button {
                            UIPasteboard.general.string = token ?? ""
                        } label: {
                            Label("复制", systemImage: "doc.on.doc")
                        }
                    }
                }
                
                Button {
                    token = mgr.sbxgettoken(path: "/var/mobile")
                } label: {
                    Text("生成令牌")
                }
                .disabled(!mgr.sbxready)
            } header: {
                Text("沙盒")
            } footer: {
                Text("可能已失效。")
            }
        }
        .navigationTitle("工具")
        .onAppear {
            if mgr.dsready {
                getaslrstate()
                isaslr = aslrstate
            }
        }
    }
}
