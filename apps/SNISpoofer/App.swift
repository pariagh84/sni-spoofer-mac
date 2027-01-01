import SwiftUI

@main struct SNISpooferApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject var tunnel = Tunnel(AppInfo(name: "SNI Spoofer", port: 20830, arguments: ["-spoofer", AppInfo.helper("sni-spoof-rs")]))
    var body: some Scene { MainWindow(title: "SNI Spoofer", tunnel: tunnel) { SpoofHome(tunnel: tunnel) } }
}

let spoofLook = Look(bg: Color(0x0F1020), surface: Color(0x181A30), raised: Color(0x232645), line: Color(0x313560), text: Color(0xEDEDFB), muted: Color(0x9A9CC4),
                     accent: Color(0xFF7A59), onAccent: Color(0x2B0D04), good: Color(0x5BE0B3), bad: Color(0xFF8C9B), corner: 24)

struct SpoofHome: View {
    @ObservedObject var tunnel: Tunnel
    @State private var s = SpoofSettings()
    @State private var loaded = false
    @State private var sharing = false
    @State private var showOptions = false
    private let look = spoofLook

    var body: some View {
        VStack(spacing: 16) {
            Masks(seen: s.sni.isEmpty ? "allowed site" : s.sni, real: server, state: tunnel.state).padding(.top, 44)
            VStack(spacing: 5) {
                Text(tunnel.title).font(.system(size: 24, weight: .semibold)).foregroundStyle(look.text)
                Group {
                    switch tunnel.state {
                    case .connected: LiveStats(tunnel: tunnel)
                    case .connecting: Text("macOS may ask for your password")
                    case .failed: Text(tunnel.detail)
                    case .off: Text("The filter sees an allowed site. You reach your own server.")
                    }
                }.font(.system(size: 13)).foregroundStyle(look.muted).multilineTextAlignment(.center).frame(minHeight: 18)
            }
            Spacer(minLength: 0)
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .bottom, spacing: 8) {
                    Field(label: "Your server link", text: $s.link, hint: "vless://, vmess:// or trojan://", mono: true)
                    Button("Paste") { s.add(NSPasteboard.general.string(forType: .string) ?? "") }
                        .buttonStyle(.plain).font(.system(size: 13, weight: .semibold)).foregroundStyle(look.accent).frame(height: 38)
                }
                Field(label: "Site the filter should see", text: $s.sni, hint: "www.example.com")
            }.disabled(tunnel.isOn).opacity(tunnel.isOn ? 0.55 : 1).panel()
            Tools(tunnel: tunnel, options: $showOptions, about: "Sites, servers")
            Choices(tunnel: tunnel, sharing: $sharing)
            Button(tunnel.state == .connected ? "Disconnect" : tunnel.state == .connecting ? "Cancel" : "Connect") {
                if tunnel.isOn { tunnel.disconnect() } else { connect() }
            }.buttonStyle(MainButton(filled: !tunnel.isOn)).disabled(s.link.isEmpty && !tunnel.isOn).opacity(s.link.isEmpty && !tunnel.isOn ? 0.45 : 1).keyboardShortcut(.defaultAction)
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .environment(\.look, look)
        .background(Backdrop(state: tunnel.state, look: look, second: Color(0x7A5CFF)))
        .onAppear { tunnel.connectNow = connect }
        .sheet(isPresented: $showOptions, onDismiss: { Secrets.save("SNI Spoofer", s) }) { SpoofOptions(tunnel: tunnel, s: $s, changed: connect).environment(\.look, look) }
        .sheet(isPresented: $sharing) { ShareSheet(tunnel: tunnel).environment(\.look, look) }
        .modifier(Shell(tunnel: tunnel, look: look, width: 420, height: 760))
        .preferredColorScheme(.dark)
        #if SNAP
        .onAppear { s.add("vless://00000000-0000-0000-0000-000000000000@my-server.example.com:443?security=tls#My%20server\ntrojan://example-only@second.example.com:443?security=tls#Second%20server") }
        #else
        .onAppear { if !loaded { loaded = true; s = Secrets.load("SNI Spoofer", SpoofSettings.self) ?? s } }
        #endif
    }

    private func connect() {
        guard !s.link.isEmpty else { return }
        if !s.servers.contains(s.link) { s.servers.append(s.link) }
        Secrets.save("SNI Spoofer", s)
        tunnel.connect(["mode": "spoof", "spoof": s.command])
    }

    private var server: String {
        if s.link.hasPrefix("vmess://") { return "your server" }
        return URLComponents(string: s.link)?.host ?? "your server"
    }
}

/// Two speech marks of one connection: the name the filter reads, and the real one.
struct Masks: View {
    let seen, real: String
    let state: ConnectionState
    @Environment(\.accessibilityReduceMotion) private var still
    private let look = spoofLook
    var body: some View {
        VStack(spacing: 0) {
            tag("The filter sees", seen, "eye.fill", look.accent, state != .connected)
            TimelineView(.animation(minimumInterval: 1 / 30, paused: still || state == .off || state == .failed)) { t in
                Canvas { c, size in
                    let time = t.date.timeIntervalSinceReferenceDate
                    for side in [-1.0, 1.0] {
                        var p = Path()
                        p.move(to: CGPoint(x: size.width / 2 + side * 92, y: 0))
                        p.addCurve(to: CGPoint(x: size.width / 2 - side * 92, y: size.height), control1: CGPoint(x: size.width / 2 + side * 92, y: size.height * 0.55), control2: CGPoint(x: size.width / 2 - side * 92, y: size.height * 0.45))
                        let color = side < 0 ? look.accent : look.good
                        c.stroke(p, with: .color(color.opacity(0.28)), lineWidth: 2)
                        if state == .connected || state == .connecting {
                            c.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [5, 17], dashPhase: -time * 46))
                        }
                    }
                }
            }.frame(height: 74)
            tag("You reach", real, "server.rack", look.good, state == .connected)
        }.accessibilityElement(children: .combine)
    }
    private func tag(_ label: String, _ value: String, _ icon: String, _ color: Color, _ lit: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.system(size: 17, weight: .semibold)).foregroundStyle(color).frame(width: 40, height: 40).background(Circle().fill(color.opacity(0.14)))
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.system(size: 12)).foregroundStyle(look.muted)
                Text(value).font(.system(size: 16, weight: .semibold)).foregroundStyle(look.text).lineLimit(1).truncationMode(.middle)
            }
            Spacer(minLength: 0)
        }
        .padding(12).frame(maxWidth: 300)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(look.surface))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(color.opacity(lit ? 0.55 : 0.15), lineWidth: 1.5))
    }
}
