VStack(alignment: .leading, spacing: 8) {
    Text("Workspaces").font(.headline)
    Divider()
    ForEach(workspaces.prefix(20)) { w in
        VStack(alignment: .leading, spacing: 2) {
            Button(action: { cmux("workspace.select", workspace_id: w.id) }) {
                HStack(spacing: 6) {
                    if let c = w.color {
                        Circle().fill(c).frame(width: 8, height: 8)
                    }
                    if w.tabs.filter { "\($0.directory)" == "" }.count > 0 {
                        Text("🌐").font(.caption)
                    }
                    Text(w.title)
                        .lineLimit(1)
                        .fontWeight(w.selected ? .semibold : .regular)
                        .foregroundColor(w.selected ? "#FFFFFF" : "secondary")
                    Spacer()
                    if w.unread > 0 {
                        Text("\(w.unread)")
                            .font(.caption)
                            .foregroundColor("#FFFFFF")
                            .padding(3)
                            .background("#FF5555")
                            .cornerRadius(6)
                    }
                }
                .padding(6)
                .background(w.selected ? "#1C1C1EE6" : "#00000000")
                .cornerRadius(6)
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
                                .foregroundColor((w.selected && t.focused) ? "#FFFFFF" : "secondary")
                        }
                        Text(t.title)
                            .lineLimit(1)
                            .font(.callout)
                            .foregroundColor((w.selected && t.focused) ? "#FFFFFF" : (t.focused ? "primary" : "secondary"))
                            .fontWeight(t.focused ? .semibold : .regular)
                        Spacer()
                    }
                    .padding(4)
                    .background((w.selected && t.focused) ? "#1C1C1EDD" : "#00000000")
                    .cornerRadius(6)
                }
            }
        }
    }
}
