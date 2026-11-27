# CYBER X ENGINE MENU v4.0.0 PRO

Hệ thống **Game Automation & Real-time Telemetry Overlay** viết bằng **Luau (`--!strict`)** trên kiến trúc **MiniReact (React-Lua)** với giao diện tối giản sắc nét (**Sirius · Fluent · Obsidian**).

## Cấu trúc thư mục

```text
CyberX-Engine-Menu/
├── default.project.json              # Cấu hình Rojo đồng bộ vào Roblox Studio
├── scripts/
│   └── build.py                      # Bundler đóng gói src/ -> dist/CyberX_Engine_Menu_Pro.luau
├── dist/
│   └── CyberX_Engine_Menu_Pro.luau   # Bản Single-File đóng gói sẵn (~3,000 dòng, ~97 KB)
└── src/
    ├── Shared/
    │   ├── Types.luau                # Kiểu dữ liệu --!strict dùng chung
    │   └── Utils.luau                # Bọc an toàn executor API (GuiParent, File, VIM, Clipboard, Input)
    ├── Engine/
    │   ├── MiniReact.luau            # React-Lua Reconciler + Hooks gọn nhẹ
    │   ├── Core.luau                 # Theme Presets, FastSignal, ConfigManager, PerfMonitor
    │   ├── Combat.luau               # Aimbot, Triggerbot, Prediction, Hitbox, Auto Parry & Dodge
    │   ├── Telemetry.luau            # Dynamic FOV, Chams, 2D Box, Target HUD, Active List, Tracers
    │   └── Movement.luau             # Speed, JumpPower, Fly, Infinite Jump, Noclip, Anti-AFK, FullBright
    ├── UI/
    │   ├── FeatureCatalog.luau       # Danh mục 6 Tab & Search Bar
    │   ├── Components.luau           # Toggle, Slider, Dropdown, Keybind, Toast, ConfigPanel
    │   └── App.luau                  # CyberXApp, Active List Sync, Reset/Unload & Bootstrap
    └── Client/
        └── Init.client.luau          # LocalScript điểm vào
```

## Tính năng chính

- **Combat & Defense**: Target Lock (Prediction + Gravity Drop + Raycast Wall Check), Triggerbot, Hitbox Expander, Auto Parry & Auto Dodge.
- **Visuals & Telemetry**: Highlight Chams, 2D Corner Box, Health Bar, Tracers, Target HUD và Active Module List.
- **Movement & World**: WalkSpeed, JumpPower, Fly, Infinite Jump, Noclip, Anti-AFK và FullBright (khôi phục sạch trạng thái khi tắt/Unload).
- **Config & Lifecycle**: Profile (`Default` / `Legit` / `Rage` / `Custom`), JSON Import/Export, Reset Default và Unload Script dọn sạch toàn bộ Engine & GUI.

## Cách sử dụng

### 1. Chạy qua Loadstring (In-game)
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Loocj-dev-real/CyberX-Engine-Menu/main/dist/CyberX_Engine_Menu_Pro.luau"))()
```

### 2. Đồng bộ bằng Rojo (Roblox Studio)
```bash
rojo serve default.project.json
```

### 3. Build lại bản Single-File sau khi sửa `src/`
```bash
python3 scripts/build.py
```

Phím tắt mặc định ẩn/hiện menu: `RightControl` (có thể đổi trong Tab **Settings & Theme**).
