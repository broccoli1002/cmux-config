// gaming.swift
// browser-mark.swift と同じ働き（ワークスペースとタブの一覧、右クリックで名前変更・色変更・ピン留め）に、
// ネオンの光る見た目を付けたサイドバー。
// cmux のサイドバーはタイマーとグラデーションが使えないので、光は止まった影（shadow）で付けている。
// 元に戻すときは `cmux sidebar select browser-mark`。
VStack(alignment: .leading, spacing: 8) {
    Text("WORKSPACES")
        .font(.system(size: 12, design: .monospaced))
        .fontWeight(.bold)
        .foregroundColor("#39FF14")
        .shadow(color: "#39FF14", radius: 6, x: 0, y: 0)
    Divider()
    ForEach(workspaces.prefix(20)) { w in
        VStack(alignment: .leading, spacing: 2) {
            Button(action: { cmux("workspace.select", workspace_id: w.id) }) {
                HStack(spacing: 6) {
                    if let c = w.color {
                        Circle().fill(c).frame(width: 8, height: 8)
                            .shadow(color: c, radius: 4, x: 0, y: 0)
                    }
                    if w.tabs.filter { "\($0.directory)" == "" }.count > 0 {
                        Text("🌐").font(.caption)
                    }
                    Text(w.title)
                        .lineLimit(1)
                        .fontWeight(w.selected ? .semibold : .regular)
                        .foregroundColor(w.selected ? "#E8FFE0" : "secondary")
                        .shadow(color: w.selected ? "#39FF14" : "#00000000", radius: 4, x: 0, y: 0)
                    Spacer()
                    if w.unread > 0 {
                        Text("\(w.unread)")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor("#000000")
                            .padding(3)
                            .background("#FFD60A")
                            .cornerRadius(6)
                            .shadow(color: "#FFD60A", radius: 4, x: 0, y: 0)
                    }
                }
                .padding(6)
                .background(w.selected ? "#0B1F0BE6" : "#00000000")
                .cornerRadius(6)
                .overlay {
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(w.selected ? "#39FF14" : "#00000000", lineWidth: 1.5)
                }
                .shadow(color: w.selected ? "#39FF14" : "#00000000", radius: 8, x: 0, y: 0)
            }
            .contextMenu {
                Button("フォルダ名にする (\(String(w.directory.split(separator: "/").last ?? "")))") {
                    cmux("workspace.action", workspace_id: w.id, action: "rename", title: String(w.directory.split(separator: "/").last ?? ""))
                }
                if let b = w.branch {
                    Button("ブランチ名にする (\(b))") {
                        cmux("workspace.action", workspace_id: w.id, action: "rename", title: b)
                    }
                }
                Button("名前をクリア") {
                    cmux("workspace.action", workspace_id: w.id, action: "clear_name")
                }
                Divider()
                Menu("色") {
                    Button("Red")     { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Red") }
                    Button("Orange")  { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Orange") }
                    Button("Amber")   { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Amber") }
                    Button("Green")   { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Green") }
                    Button("Teal")    { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Teal") }
                    Button("Blue")    { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Blue") }
                    Button("Indigo")  { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Indigo") }
                    Button("Purple")  { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Purple") }
                    Button("Magenta") { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Magenta") }
                    Button("Rose")    { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Rose") }
                    Button("Brown")   { cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Brown") }
                    Button("Charcoal"){ cmux("workspace.action", workspace_id: w.id, action: "set_color", color: "Charcoal") }
                    Divider()
                    Button("色をクリア") { cmux("workspace.action", workspace_id: w.id, action: "clear_color") }
                }
                Divider()
                Button(w.pinned ? "ピン留めを外す" : "ピン留め") {
                    cmux("workspace.action", workspace_id: w.id, action: w.pinned ? "unpin" : "pin")
                }
            }
            ForEach(w.tabs.prefix(12)) { t in
                Button(action: { cmux("surface.focus", surface_id: t.surfaceId != nil && t.surfaceId != "" ? t.surfaceId : t.id) }) {
                    HStack(spacing: 6) {
                        Text("").frame(width: 8)
                        if "\(t.directory)" == "" {
                            Text("🌐").font(.caption)
                        } else {
                            Image(systemName: "terminal")
                                .imageScale(.small)
                                .foregroundColor((w.selected && t.focused) ? "#39FF14" : "secondary")
                                .shadow(color: (w.selected && t.focused) ? "#39FF14" : "#00000000", radius: 3, x: 0, y: 0)
                        }
                        Text(t.title)
                            .lineLimit(1)
                            .font(.callout)
                            .foregroundColor((w.selected && t.focused) ? "#39FF14" : (t.focused ? "primary" : "secondary"))
                            .fontWeight(t.focused ? .semibold : .regular)
                            .shadow(color: (w.selected && t.focused) ? "#39FF14" : "#00000000", radius: 3, x: 0, y: 0)
                        Spacer()
                    }
                    .padding(4)
                    .background((w.selected && t.focused) ? "#0B1F0BCC" : "#00000000")
                    .cornerRadius(6)
                }
            }
        }
    }
}
