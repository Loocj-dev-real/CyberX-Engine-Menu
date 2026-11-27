# CYBER X ENGINE MENU v4.0.0 ULTRA PRO

Hệ thống **Game Automation & Real-time Telemetry Overlay** viết hoàn toàn bằng **Luau (`--!strict`)** trên kiến trúc **React-Lua (`MiniReact`)** kết hợp phong cách UI hiện đại (**Rayfield · Fluent UI · Orion · Sirius Sense**).

## Cấu trúc thư mục

```text
CyberX-Engine-Menu/
├── default.project.json              # Cấu hình Rojo đồng bộ vào Roblox Studio
├── dist/
│   └── CyberX_Engine_Menu_Pro.luau   # Bản Single-File đóng gói sẵn (dán 1 lần vào LocalScript)
└── src/
    ├── Shared/
    │   └── Types.luau                # Kiểu dữ liệu --!strict dùng chung toàn hệ thống
    ├── Engine/
    │   ├── MiniReact.luau            # React-Lua Reconciler + Hooks + In-place Diffing
    │   ├── Core.luau                 # Theme Presets, FastSignal, EventBus, ConfigManager, PerfMonitor
    │   ├── Combat.luau               # Aimbot, Prediction, Team/Wall Check, Hitbox, Auto Parry
    │   └── Telemetry.luau            # Dynamic FOV, Chams, 2D Corner Box, Health Bar, Tracers
    ├── UI/
    │   ├── FeatureCatalog.luau       # Danh mục 5 Tab & Global Search Bar
    │   ├── Components.luau           # Toggle, Slider, Dropdown, KeybindPicker, Toast, Sidebar, Header
    │   └── App.luau                  # CyberXEngineApp & Bootstrap
    └── Client/
        └── Init.client.luau          # LocalScript điểm vào
```

## Cách sử dụng

### Cách 1: Đồng bộ bằng Rojo (Khuyên dùng cho Developer)
1. Cài đặt [Rojo](https://rojo.space/).
2. Chạy lệnh `rojo serve default.project.json` tại thư mục gốc repo.
3. Kết nối plugin Rojo trong **Roblox Studio** và nhấn **Play**.

### Cách 2: Dán trực tiếp Single-File vào Roblox Studio
1. Mở file `dist/CyberX_Engine_Menu_Pro.luau` và copy toàn bộ nội dung.
2. Tạo một `LocalScript` trong `StarterPlayerScripts` hoặc `StarterGui`, dán code vào và nhấn **Play**.

Phím tắt mặc định ẩn/hiện menu: `RightControl` (có thể đổi trong Tab **Settings & Theme**).
