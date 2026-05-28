# JotJotApp Bundle Identifier 缺失修复 — 开发实施方案

角色：架构师 agent
依据 PRD：`docs/prd/fix-bundleid-missing-prd.md`
目标：为 JotJotApp 的 iOS 模拟器构建产物注入 `CFBundleIdentifier`，消除 BackboardServices 的 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误。

---

## PRD 对齐结论

已阅读 `docs/prd/fix-bundleid-missing-prd.md`，对 PRD 无异议。

本方案只处理 SwiftPM 构建配置中 Info.plist 缺少 `CFBundleIdentifier` 的问题，不修改首页、Tab、导航、记账解析、存储、预算、统计、App Intents 或任何业务逻辑。

---

## 问题判断

### 根因确认

当前 `Package.swift` 中 `JotJotApp` 已声明为 `.executableTarget`，`JotJotApp.swift` 已包含 `@main` 标记。App 可在 iOS 模拟器启动，但控制台报错：

```
failure in void __BKSHIDEvent__BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__(NSBundle *__strong)
(BKSHIDEvent.m:92) : missing bundleID for main bundle
```

检查 SwiftPM 自动生成的 Info.plist（`.build/index-build/arm64-apple-macosx/debug/JotJotApp.build/Info.plist`）：

```xml
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh-Hans</string>
</dict>
```

确认：自动生成的 Info.plist **仅包含** `CFBundleDevelopmentRegion`，缺少 `CFBundleIdentifier`、`CFBundleName`、`CFBundleExecutable` 等关键键值。iOS 模拟器的 BackboardServices 在注册 HID 事件时依赖主 Bundle 的 `CFBundleIdentifier`，找不到即触发报错。

### SwiftPM 的限制

SwiftPM 的 `executableTarget` 在构建 iOS 目标时：
- 自动生成的 Info.plist **不包含** `CFBundleIdentifier`
- 没有原生的 `INFOPLIST_FILE` 或 `PRODUCT_BUNDLE_IDENTIFIER` 构建设置支持（与 Xcode project 不同）
- 没有类似 `.applicationTarget()` 的声明方式

---

## 涉及模块

| 模块 | 文件 | 处理方式 | 说明 |
| --- | --- | --- | --- |
| SwiftPM package 声明 | `Package.swift` | 修改 | 为 `JotJotApp` target 添加 `linkerSettings`，通过链接器标志嵌入自定义 Info.plist |
| 自定义 Info.plist | `Sources/JotJotApp/Info.plist` | 新增 | 包含 `CFBundleIdentifier` 等关键键值的手写 plist 文件 |
| App 启动入口 | `Sources/JotJotApp/JotJotApp.swift` | 不修改 | 已有 `@main public struct JotJotApp: App` |
| App 根界面 | `Sources/JotJotApp/AppShellView.swift` | 不修改 | 启动后仍进入现有 `AppShellView` |
| 核心模块 | `Sources/JotJotCore` | 不修改 | 继续由 `JotJotApp` 和测试依赖 |
| Intents 模块 | `Sources/JotJotIntents` | 不修改 | 继续由 `JotJotApp` 依赖 |
| 测试模块 | `Tests/JotJotCoreTests` | 不修改 | 用于回归核心逻辑 |

---

## 数据结构

### Info.plist 键值设计

新增文件 `Sources/JotJotApp/Info.plist` 的内容：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh-Hans</string>
    <key>CFBundleExecutable</key>
    <string>JotJotApp</string>
    <key>CFBundleIdentifier</key>
    <string>com.jotjot.JotJotApp</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>JotJot</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
</dict>
</plist>
```

**键值说明：**

| 键 | 值 | 说明 |
| --- | --- | --- |
| `CFBundleDevelopmentRegion` | `zh-Hans` | 与 SwiftPM `defaultLocalization` 一致 |
| `CFBundleExecutable` | `JotJotApp` | 与 target name 一致 |
| `CFBundleIdentifier` | `com.jotjot.JotJotApp` | 本次修复核心键，采用反向域名规范，与 package name `JotJot` + target name `JotJotApp` 对应 |
| `CFBundleInfoDictionaryVersion` | `6.0` | Info.plist 格式版本标准值 |
| `CFBundleName` | `JotJot` | 用户可见的 App 名称 |
| `CFBundlePackageType` | `APPL` | 标识为 Application 类型 |
| `CFBundleShortVersionString` | `1.0` | 初始版本号，后续随版本迭代更新 |
| `CFBundleVersion` | `1` | 初始构建号 |

### CFBundleIdentifier 值选择依据

- 值为 `com.jotjot.JotJotApp`，采用反向域名规范
- 基于项目名称 `JotJot` 和 target 名称 `JotJotApp` 组合
- 一旦确定，不应随意变更，避免影响沙盒数据、Keychain 访问等
- 此值稳定，不依赖 `$(PRODUCT_BUNDLE_IDENTIFIER)` 等 Xcode 构建变量（SwiftPM 不提供这些变量）

---

## 接口 / 组件设计

本次无业务接口变化，也不新增组件。

### 工程接口变化

唯一工程接口变化：

- SwiftPM 对 `JotJotApp` `executableTarget` 新增 `linkerSettings`，通过链接器标志 `-sectcreate __TEXT __info_plist` 将自定义 Info.plist 嵌入二进制的 `__TEXT,__info_plist` section。
- 新增 `Sources/JotJotApp/Info.plist` 文件。

### 技术原理

链接器标志 `-sectcreate <segment> <section> <file>` 会将指定文件的内容创建为二进制中指定 segment/section 的内容。iOS 系统在加载 App 时会从 `__TEXT,__info_plist` section 读取 Info.plist 数据。

这是 Apple 平台原生支持的 Info.plist 嵌入方式，Xcode 自身也使用相同机制。此方式：

- 不影响 macOS 构建（macOS 的 App Bundle 同样读取此 section，内容兼容）
- 不改变 target 类型（仍为 `executableTarget`）
- 不引入 `.xcodeproj`
- 嵌入的 Info.plist 在运行时会被 `Bundle.main.infoDictionary` 正确读取

### 保持不变

- `LedgerAppStore` 的 `@StateObject` 创建与 `.environmentObject(store)` 注入
- `AppShellView` 的根视图结构、Tab、页面入口和可访问性行为
- `JotJotCore` 与 `JotJotIntents` 的 public API
- 存储路径、UserDefaults key、通知名、App Intent 定义和解析逻辑
- `JotJotApp` 的 `@main public struct JotJotApp: App` 入口声明

---

## 改动步骤

### 步骤 1：新建 Info.plist 文件

创建文件 `Sources/JotJotApp/Info.plist`，内容见上方"Info.plist 键值设计"章节。

**注意**：此文件不能作为 SwiftPM 的 `resources` 声明加入 target，否则 SwiftPM 会尝试将 `Info.plist` 作为资源复制到 bundle 中，导致构建冲突（SwiftPM 禁止 target 产物中包含名为 `Info.plist` 的顶级文件）。此文件仅通过链接器标志引用。

### 步骤 2：修改 Package.swift

在 `Package.swift` 的 `JotJotApp` `executableTarget` 声明中添加 `linkerSettings`：

**修改位置**：`Package.swift` 第 23-26 行

**修改前**：

```swift
.executableTarget(
    name: "JotJotApp",
    dependencies: ["JotJotCore", "JotJotIntents"]
),
```

**修改后**：

```swift
.executableTarget(
    name: "JotJotApp",
    dependencies: ["JotJotCore", "JotJotIntents"],
    linkerSettings: [
        .unsafeFlags([
            "-Xlinker", "-sectcreate",
            "-Xlinker", "__TEXT",
            "-Xlinker", "__info_plist",
            "-Xlinker", "Sources/JotJotApp/Info.plist"
        ])
    ]
),
```

**说明**：
- 路径 `Sources/JotJotApp/Info.plist` 相对于 package root，与 SwiftPM 的路径约定一致
- `.unsafeFlags` 是 SwiftPM 中传递自定义链接器标志的唯一方式
- 标志含义：`-sectcreate __TEXT __info_plist <file>` 将文件内容创建为 `__TEXT` segment 下 `__info_plist` section 的数据
- `-Xlinker` 前缀确保标志传递给链接器而非编译器

### 步骤 3：验证构建

1. 执行 `swift build` 验证 Package 声明语法和编译链接无误
2. 在 Xcode 中选择 `JotJotApp` scheme + iOS Simulator 目的地，点击 Run
3. 检查控制台是否仍出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误
4. 检查 App 在模拟器中触摸交互是否正常

### 步骤 4：验证 Bundle 内容（可选）

```bash
# 查看 iOS 模拟器构建产物中的 Info.plist
plutil -p ~/Library/Developer/Xcode/DerivedData/JotJot-*/Build/Products/Debug-iphonesimulator/JotJotApp.app/Info.plist
```

期望输出中包含 `CFBundleIdentifier` = `com.jotjot.JotJotApp`。

---

## 风险点

### 高风险

1. **`unsafeFlags` 影响包依赖**：使用 `.unsafeFlags` 的包不能被其他 SwiftPM 包作为依赖。当前 `JotJotApp` 是 executable product 而非 library product，不会被外部包依赖，因此此风险可接受。

2. **链接器标志跨平台兼容性**：`-sectcreate` 是 Apple ld64 链接器专有标志。如果未来项目需要在 Linux 上构建 `JotJotApp`，此标志会导致链接失败。当前项目仅面向 Apple 平台（iOS/macOS），此风险可接受。

3. **SwiftPM 路径解析**：`-sectcreate` 中的文件路径需相对于 SwiftPM 构建工作目录正确解析。如果 SwiftPM 的构建工作目录不是 package root，路径可能无效。需验证 `swift build` 和 Xcode 构建两种场景下路径均有效。若路径解析失败，可能需要调整为绝对路径或使用 `$(SRCROOT)` 等 Xcode 构建变量，但这会降低纯 SwiftPM 命令行构建的可移植性。

### 中风险

4. **Info.plist 与 SwiftPM 自动生成内容的合并**：SwiftPM 仍会自动生成包含 `CFBundleDevelopmentRegion` 的 Info.plist 并放入 bundle 根目录。通过 `-sectcreate` 嵌入的 Info.plist 位于二进制的 `__TEXT,__info_plist` section，是独立的。iOS 系统优先读取二进制 section 中的 Info.plist，因此自定义内容会覆盖自动生成内容。两者可能存在 `CFBundleDevelopmentRegion` 键的重复，但不会导致冲突（系统取二进制 section 中的值）。

5. **macOS 目标影响**：`-sectcreate` 标志同时应用于 iOS 和 macOS 构建。macOS App Bundle 同样支持 `__TEXT,__info_plist` section。如果 SwiftPM 对 macOS 构建已自动生成完整的 Info.plist（包含 `CFBundleIdentifier`），则嵌入的自定义 Info.plist 会覆盖它。需要验证 macOS 构建产物中 Info.plist 的最终内容是否正确。

### 低风险

6. **Xcode 缓存**：修改 `Package.swift` 后 Xcode 可能缓存旧的构建产物。需清理 DerivedData 后重新构建。此行为属于验证说明，不是代码缺陷。

7. **增量构建**：修改 `Info.plist` 文件后，由于它不是 SwiftPM 跟踪的源文件或资源，增量构建可能不会检测到变更。需执行 clean build 才能确保新 Info.plist 生效。

8. **`CFBundleIdentifier` 值稳定性**：值 `com.jotjot.JotJotApp` 一旦确定并用于沙盒数据、Keychain 等，后续不应变更。当前项目尚未发布，不存在已有沙盒数据，此风险可忽略。

---

## 测试建议

### 必跑验证

1. **Package 声明检查**
   - 命令：`swift package describe`
   - 期望：`JotJotApp` product 显示为 executable，target 依赖仍包含 `JotJotCore` 和 `JotJotIntents`，linkerSettings 存在

2. **SwiftPM 基础编译**
   - 命令：`swift build`
   - 期望：编译链接成功，不因 `unsafeFlags` 或 Info.plist 路径问题报错

3. **核心测试回归**
   - 命令：`swift test`
   - 期望：`JotJotCoreTests` 通过

4. **iOS 模拟器运行验证**（核心验收项）
   - 在 Xcode 中选择 `JotJotApp` scheme + 任一 iOS Simulator
   - 点击 Run
   - 期望：App 启动后控制台不再出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误
   - 期望：触摸交互（点击、滑动）正常响应

5. **Bundle 内容验证**
   - 检查构建产物的 Info.plist 中 `CFBundleIdentifier` 值为 `com.jotjot.JotJotApp`
   - 命令：`plutil -p <app_bundle_path>/Info.plist | grep CFBundleIdentifier`

6. **Bundle.main.infoDictionary 运行时验证**（可选）
   - 在 App 启动后打印 `Bundle.main.infoDictionary`，确认包含 `CFBundleIdentifier` 键

### macOS 构建验证

7. **macOS 构建不受影响**
   - 命令：`swift build --arch arm64`（macOS native build）
   - 期望：编译链接成功
   - 检查 macOS 构建产物的 Info.plist 是否正常

### 缓存问题复验

如果 Xcode 没有反映变更：

1. 关闭 Xcode
2. 清理 DerivedData：`rm -rf ~/Library/Developer/Xcode/DerivedData/JotJot-*`
3. 重新打开 package 或 `.swiftpm/xcode/package.xcworkspace`
4. 等待 package resolve 完成
5. 再次运行

---

## 回滚 / 兼容考虑

### 回滚方式

将 `Package.swift` 中 `JotJotApp` 的 `executableTarget` 声明恢复为无 `linkerSettings` 的版本，并删除 `Sources/JotJotApp/Info.plist` 文件。

回滚后恢复原问题：iOS 模拟器中 `CFBundleIdentifier` 缺失，BackboardServices 报错。

### 回滚影响

仅影响 iOS 模拟器调试体验，不影响 App 业务功能、macOS 构建、核心模块和测试。

### 兼容性

- 不修改任何持久化数据结构、文件路径、UserDefaults key、迁移逻辑、业务模型或 UI 结构
- 不修改 `JotJotCore` 和 `JotJotIntents` 的 public API
- 不修改模块依赖关系
- `JotJotApp` 仍为 `executableTarget`，不退化为 library target
- `CFBundleIdentifier` 值 `com.jotjot.JotJotApp` 是首次引入，不存在已有数据兼容性问题

### 替代方案

如果 `-sectcreate` 链接器标志方案在特定场景下不可用（如路径解析问题、与未来 SwiftPM 版本不兼容等），可评估以下替代方案：

1. **Xcode 构建后脚本**：在 Xcode scheme 中添加 Run Script phase，将 Info.plist 复制到构建产物并设置 `INFOPLIST_FILE`。缺点：依赖 Xcode scheme 配置，脱离纯 SwiftPM 工作流。

2. **最小 Xcode Project 包装**：创建 `.xcodeproj`，其中定义 iOS App Target，引用 SwiftPM package 的 `JotJotCore` 和 `JotJotIntents`。缺点：引入 `.xcodeproj`，违反 PRD 中"不引入手写 `.xcodeproj`"的约束（除非架构方案证明 SwiftPM only 无法满足需求）。

3. **XcodeGen / Tuist**：通过声明式配置生成 Xcode 工程。缺点：引入额外工具依赖，同样违反纯 SwiftPM 约束。

推荐优先实施 `-sectcreate` 方案。替代方案需策划 agent 确认扩大工程范围后方可进入实施。

---

## 程序员 Agent 交接要求

程序员 agent 实施前需阅读：

- `docs/prd/fix-bundleid-missing-prd.md`
- `docs/dev/fix-bundleid-missing-dev.md`（本文档）

实施后需产出：

- `Package.swift` 实际改动说明
- `Sources/JotJotApp/Info.plist` 文件创建确认
- SwiftPM 编译链接验证结果（`swift build` 是否成功）
- iOS 模拟器运行验证结果（是否仍出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误）
- macOS 构建验证结果
- 构建产物 Info.plist 内容确认（`CFBundleIdentifier` 值）
- 是否遇到路径解析、缓存、签名或工具链限制类问题
- 明确说明未修改 UI、业务逻辑、存储、解析、预算、统计和 App Intents

---

## 附录：关键文件路径

| 文件 | 路径 |
| --- | --- |
| Package.swift | `/Users/ericchen/Code/GitHub/JotJot/Package.swift` |
| JotJotApp 入口 | `/Users/ericchen/Code/GitHub/JotJot/Sources/JotJotApp/JotJotApp.swift` |
| 新增 Info.plist | `/Users/ericchen/Code/GitHub/JotJot/Sources/JotJotApp/Info.plist` |
| PRD 文档 | `/Users/ericchen/Code/GitHub/JotJot/docs/prd/fix-bundleid-missing-prd.md` |
| 本文档 | `/Users/ericchen/Code/GitHub/JotJot/docs/dev/fix-bundleid-missing-dev.md` |
| SwiftPM 自动生成 Info.plist 示例 | `.build/index-build/arm64-apple-macosx/debug/JotJotApp.build/Info.plist` |
