import SwiftUI

/// What the user entered. Links hold passwords, so this is kept in the keychain.
struct SpoofSettings: Codable, Equatable {
    var link = "", sni = "www.hcaptcha.com", ip = ""
    var servers: [String] = []          // every saved link; `link` is the one in use
    var connect = 5, confirm = 2, keepAlive = 11

    init() {}
    /// Settings of the first version have only three of these.
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self), new = SpoofSettings()
        link = try c.decodeIfPresent(String.self, forKey: .link) ?? new.link
        sni = try c.decodeIfPresent(String.self, forKey: .sni) ?? new.sni
        ip = try c.decodeIfPresent(String.self, forKey: .ip) ?? new.ip
        servers = try c.decodeIfPresent([String].self, forKey: .servers) ?? (link.isEmpty ? [] : [link])
        connect = try c.decodeIfPresent(Int.self, forKey: .connect) ?? new.connect
        confirm = try c.decodeIfPresent(Int.self, forKey: .confirm) ?? new.confirm
        keepAlive = try c.decodeIfPresent(Int.self, forKey: .keepAlive) ?? new.keepAlive
    }

    var command: [String: Any] { ["link": link, "sni": sni, "ip": ip, "connect": connect, "confirm": confirm, "keepAlive": keepAlive] }

    /// Takes every server link out of a pasted text.
    mutating func add(_ text: String) {
        let found = text.split(whereSeparator: \.isWhitespace).map(String.init).filter { l in ["vless://", "vmess://", "trojan://"].contains { l.lowercased().hasPrefix($0) } }
        for l in found where !servers.contains(l) { servers.append(l) }
        if let first = found.first { link = first; ip = "" }
    }

    static func name(_ link: String) -> String {
        if link.lowercased().hasPrefix("vmess://") {
            let b = String(link.dropFirst(8)).replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
            if let d = Data(base64Encoded: b + String(repeating: "=", count: (4 - b.count % 4) % 4)), let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any] {
                return (j["ps"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? j["add"] as? String ?? "VMess server"
            }
            return "VMess server"
        }
        let tag = link.components(separatedBy: "#").dropFirst().joined(separator: "#").removingPercentEncoding ?? ""
        return tag.isEmpty ? URLComponents(string: link)?.host ?? "Server" : tag
    }
}

struct SpoofOptions: View {
    @ObservedObject var tunnel: Tunnel
    @Binding var s: SpoofSettings
    let changed: () -> Void
    @State private var before = SpoofSettings()
    @Environment(\.look) var look
    @Environment(\.dismiss) var dismiss
    private var running: Bool { tunnel.test?.running == true }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetHeader(title: "More options").padding([.horizontal, .top], 20).padding(.bottom, 14)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    sites
                    servers
                    OptionGroup(title: "Server address", note: "Only needed if the server's name is blocked. A Cloudflare address also works for servers behind Cloudflare.") {
                        Field(label: "IP address", text: $s.ip, hint: "Found automatically", mono: true)
                    }
                    OptionGroup(title: "Timing", note: "Raise the first two on a slow network.") {
                        VStack(spacing: 6) {
                            NumberRow(title: "Wait for the server", note: "Until it picks up", value: $s.connect, range: 2...60, unit: " s")
                            NumberRow(title: "Wait for the decoy", note: "Until the allowed site was shown", value: $s.confirm, range: 1...30, unit: " s")
                            NumberRow(title: "Check a quiet line", note: "So that it is not dropped", value: $s.keepAlive, range: 5...120, unit: " s")
                        }
                    }
                }.padding(.horizontal, 20).padding(.bottom, 20)
            }
            if tunnel.isOn && s != before {
                Button("Connect again with these options") { dismiss(); changed() }.buttonStyle(MainButton()).padding(16).background(look.surface)
            }
        }
        .frame(width: 440, height: 720).background(look.surface)
        .onAppear { before = s }
        .onDisappear { tunnel.send(["cmd": "stopTest"]) }
    }

    private var sites: some View {
        OptionGroup(title: "Site the filter should see", note: "The app tries more than 600 well-known sites on your network and shows which ones get through.") {
            Field(label: "Site in use", text: $s.sni, hint: "www.example.com", mono: true)
            HStack(spacing: 8) {
                Button("Test this site") { tunnel.send(["cmd": "testSite", "spoof": s.command]) }.disabled(running || s.sni.isEmpty)
                Spacer()
                Button(running ? "Stop" : "Find sites that work") { tunnel.send(running ? ["cmd": "stopTest"] : ["cmd": "findSites", "spoof": s.command]) }.buttonStyle(SmallButton(strong: true))
            }.buttonStyle(SmallButton())
            if let t = tunnel.test, t.kind == "sites" { TestView(test: t, what: t.total == 1 ? "site" : "sites", picked: s.sni) { s.sni = $0 } }
        }
    }

    private var servers: some View {
        OptionGroup(title: "Saved servers", note: "Paste one or more links. Each goes on a line of its own.") {
            VStack(spacing: 6) {
                ForEach(s.servers, id: \.self) { l in
                    HStack(spacing: 6) {
                        ChoiceRow(title: SpoofSettings.name(l), note: l.components(separatedBy: "://")[0].uppercased(), picked: l == s.link) { s.link = l; s.ip = "" }
                        Button { s.servers.removeAll { $0 == l }; if s.link == l { s.link = s.servers.first ?? ""; s.ip = "" } } label: {
                            Image(systemName: "trash").font(.system(size: 13)).foregroundStyle(look.muted).frame(width: 32, height: 48).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityLabel("Remove \(SpoofSettings.name(l))")
                    }
                }
            }
            Button("Paste links") { s.add(NSPasteboard.general.string(forType: .string) ?? "") }.buttonStyle(SmallButton())
        }
    }
}
