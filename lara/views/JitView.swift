//
//  JitView.swift
//  lara
//
//  Created by ruter on 06.04.26.
//

import SwiftUI

struct proc: Identifiable {
    let id = UUID()
    let name: String
    let bundle: String
    let path: String
    let icon: UIImage?
}

struct JitView: View {
    @State private var query = ""
    @State private var processes: [proc] = []
    @State private var issetup = false
    @State private var showsetup = false
    @State private var showresetup = false
    
    var body: some View {
        NavigationStack {
            List {
                if !issetup {
                    Section("初始设置") {
                        Text("列出应用前需要完成初始设置。")
                        
                        Button("运行设置") {
                            showsetup = true
                        }
                    }
                } else {
                    HStack {
                        TextField("搜索", text: $query)
                        
                        Button {
                            loadprocs()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                    
                    Section {
                        ForEach(processes) { proc in
                            HStack {
                                if let icon = proc.icon {
                                    Image(uiImage: icon)
                                        .resizable()
                                        .frame(width: 32, height: 32)
                                        .cornerRadius(6)
                                } else {
                                    Image("unknown")
                                        .resizable()
                                        .frame(width: 32, height: 32)
                                        .cornerRadius(6)
                                }

                                VStack(alignment: .leading) {
                                    Text(proc.name)
                                        .font(.headline)
                                    Text(proc.bundle)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("LaraJIT")
        }
        .onAppear {
            if issetup {
                loadprocs()
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showresetup = true
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath")
                }
            }
        }
        .alert("重置设置？", isPresented: $showresetup) {
            Button("取消", role: .cancel) { }
            Button("重置", role: .destructive) {
                issetup = false
                processes.removeAll()
            }
        } message: {
            Text("这将重置设置，需要重新运行。")
        }
        .sheet(isPresented: $showsetup) {
            NavigationView {
                List {
                    Section(header: Text("步骤 1")) {
                        Text("从下方链接下载最新的 .zip 文件，然后解压到你喜欢的位置。稍后会用到。")
                        Button("打开链接") {
                            UIApplication.shared.open(URL(string: "https://github.com/haxi0/WDBDDISSH/releases")!)
                        }
                    }
                    
                    Section(header: Text("步骤 2")) {
                        Text("从下方链接下载文件。它应当会出现在“设置”中。安装它，如果尚未断开手机与电脑的连接，请先断开，然后重启设备。")
                        Button("安装描述文件") {
                            UIApplication.shared.open(URL(string: "https://roooot.dev/lara/jit/cert.pem")!)
                        }
                    }
                    
                    Section(header: Text("步骤 3")) {
                        Text("重启后，点击下方按钮将 iPhoneDebug.pem 替换为 cert.pem。请确保你未连接电脑！")
                        Button("替换文件") {
                            replacedebug()
                        }
                    }
                    
                    Section(header: Text("步骤 4")) {
                        Text("替换文件后，将设备连接到电脑。运行下方命令以挂载第一步中的镜像。")
                        VStack {
                            Text("ideviceimagemounter DeveloperDiskImageModified_YourVersionHere.dmg DeveloperDiskImageModified_YourVersionHere.dmg.signature")
                                .font(.custom("Menlo", size: 15))
                                .foregroundColor(.white)
                                .padding()
                        }
                        .textSelection(.enabled)
                        .background(
                            Color.black
                                .cornerRadius(5)
                        )
                    }
                    
                    Section(header: Text("步骤 5")) {
                        Text("恭喜！如果没有遇到任何错误，你已经完成了设置。")
                        Button("前往 Discord 服务器") {
                            UIApplication.shared.open(URL(string: "https://dsc.gg/haxi0sm")!)
                        }
                    }
                }
                .navigationTitle("初始设置")
                .environment(\.defaultMinListRowHeight, 50)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("完成") {
                            issetup = true
                            showsetup = false
                            loadprocs()
                        }
                    }
                }
            }
        }
    }
    
    func replacedebug() {
        guard let certURL = Bundle.main.url(forResource: "cert", withExtension: "pem") else {
            DispatchQueue.main.async {
                globallogger.log("cert.pem not found")
            }
            return
        }
        
        do {
            let fileData = try Data(contentsOf: certURL)
            let success = laramgr.shared.vfsoverwritewithdata(
                target: "/System/Library/Lockdown/iPhoneDebug.pem",
                data: fileData
            )
            
            DispatchQueue.main.async {
                if success {
                    globallogger.log("vfs overwrite success")
                } else {
                    globallogger.log("vfs overwrite failed")
                }
            }
        } catch {
            DispatchQueue.main.async {
                globallogger.log("failed to read cert.pem")
            }
        }
    }
        
    func loadprocs() {
        DispatchQueue.global(qos: .userInitiated).async {
            var apps: [proc] = []
            let paths = ["/Applications", "/var/containers/Bundle/Application"]
            
            for path in paths {
                guard let items = try? FileManager.default.contentsOfDirectory(atPath: path) else { continue }
                
                for item in items {
                    let itempath = path + "/" + item
                    var isdir: ObjCBool = false
                    if FileManager.default.fileExists(atPath: itempath, isDirectory: &isdir), isdir.boolValue {
                        
                        if path == "/var/containers/Bundle/Application" {
                            guard let uuiditems = try? FileManager.default.contentsOfDirectory(atPath: itempath) else { continue }
                            
                            for uuidItem in uuiditems {
                                let appbundlepath = itempath + "/" + uuidItem
                                if appbundlepath.hasSuffix(".app") {
                                    addapp(atPath: appbundlepath, to: &apps)
                                }
                            }
                        } else {
                            if itempath.hasSuffix(".app") {
                                addapp(atPath: itempath, to: &apps)
                            }
                        }
                    }
                }
            }
            
            if !query.isEmpty {
                apps = apps.filter { $0.name.lowercased().contains(query.lowercased()) }
            }
            
            apps.sort { $0.name.lowercased() < $1.name.lowercased() }
            
            DispatchQueue.main.async {
                processes = apps
            }
        }
    }
        
    func addapp(atPath apppath: String, to apps: inout [proc]) {
        let infopath = apppath + "/Info.plist"
        var name = (apppath as NSString).lastPathComponent
        var bundle = "未知"
        var icon: UIImage? = nil
        
        if let info = NSDictionary(contentsOfFile: infopath) {
            
            if let displayname = info["CFBundleDisplayName"] as? String {
                name = displayname
            } else if let bundlename = info["CFBundleName"] as? String {
                name = bundlename
            }
            
            if let bid = info["CFBundleIdentifier"] as? String {
                bundle = bid
            }
            
            if let icons = info["CFBundleIcons"] as? [String: Any],
               let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
               let iconfiles = primary["CFBundleIconFiles"] as? [String],
               let iconname = iconfiles.last {
                
                let iconpath = apppath + "/" + iconname
                
                if let image = UIImage(contentsOfFile: iconpath) {
                    icon = image
                } else if let image = UIImage(contentsOfFile: iconpath + "@2x.png") {
                    icon = image
                } else if let image = UIImage(contentsOfFile: iconpath + ".png") {
                    icon = image
                }
            }
        }
        
        let finalicon = icon ?? UIImage(named: "unknown")
        apps.append(proc(name: name, bundle: bundle, path: apppath, icon: finalicon))
    }
}
