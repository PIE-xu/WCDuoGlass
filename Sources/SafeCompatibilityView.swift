import SwiftUI
import UIKit
import Darwin

private enum DeviceCompatibility {
    static var systemVersion: String {
        UIDevice.current.systemVersion
    }

    static var buildVersion: String {
        var size = 0
        guard sysctlbyname("kern.osversion", nil, &size, nil, 0) == 0, size > 0 else {
            return "未知"
        }
        var buffer = [CChar](repeating: 0, count: size)
        guard sysctlbyname("kern.osversion", &buffer, &size, nil, 0) == 0 else {
            return "未知"
        }
        return String(cString: buffer)
    }

    static var requiresSafeMode: Bool {
        let parts = systemVersion.split(separator: ".").compactMap { Int($0) }
        guard parts.count >= 2 else { return true }
        return parts[0] > 27 || (parts[0] == 27 && parts[1] >= 3)
    }
}

struct SafeCompatibilityView: View {
    private var systemReport: String {
        "设备系统：iOS \(DeviceCompatibility.systemVersion)\\n系统构建号：\(DeviceCompatibility.buildVersion)\\n兼容性提示：原版沙盒访问方案在 iOS 27.3 beta 2 起已知失效。此安全版不会访问或修改微信私有数据。"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("设备系统", systemImage: "iphone")
                            .font(.headline)
                        LabeledContent("iOS 版本", value: DeviceCompatibility.systemVersion)
                        LabeledContent("系统构建号", value: DeviceCompatibility.buildVersion)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 10) {
                        Label("兼容性结论", systemImage: "shield.lefthalf.filled")
                            .font(.headline)
                        Text(DeviceCompatibility.requiresSafeMode
                             ? "当前系统处于原版沙盒访问方案已知不兼容的版本范围。"
                             : "当前系统版本未达到已知的不兼容版本门槛；这不代表沙盒访问一定可用。")
                            .font(.body)
                        Text("原项目依赖的沙盒漏洞已在 iOS 27.3 beta 2 起修补。仅凭系统版本号无法确认 beta 构建差异；修改版本号判断也不能恢复该能力。")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 10) {
                        Label("安全模式", systemImage: "lock.shield")
                            .font(.headline)
                        Label("不申请微信容器访问令牌", systemImage: "checkmark.circle")
                        Label("不扫描或读取微信私有目录", systemImage: "checkmark.circle")
                        Label("不修改微信实验缓存", systemImage: "checkmark.circle")
                        Label("不显示虚假的开启成功状态", systemImage: "checkmark.circle")
                    }
                    .font(.subheadline)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))

                    ShareLink(item: systemReport) {
                        Label("分享系统诊断信息", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Text("此版本仅提供本机系统信息与兼容性说明。它不会改变微信界面，也不会绕过 iOS 安全机制。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("微信玻璃 · 安全兼容版")
        }
    }
}
