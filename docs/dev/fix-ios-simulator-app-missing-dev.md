# JotJotApp iOS 模拟器 .app Bundle 缺失修复 — 开发实施方案

角色：架构师 agent
依据 PRD：`docs/prd/fix-ios-simulator-app-missing-prd.md`
目标：使 JotJotApp 以标准 `.app` bundle 结构安装到 iOS 模拟器，SpringBoard 能正确识别并在主屏幕展示 App 图标。

---

## PRD 对齐结论

已阅读 `docs/prd/fix-ios-simulator-app-missing-prd.md`，对 PRD 无异议。

本方案只解决 SwiftPM `executableTarget` 不生成 `.app` bundle 的工程问题，不修改任何业务逻辑、UI 交互、存储、解析、预算、统计或 App Intents。

---

## 方案评估

### 方向 1：引入最小 Xcode Project 包装 ✅ 推荐

**原理**：创建极简 `.xcodeproj`，仅含一个 iOS App Target。Xcode 原生生成 `.app` bundle，无需手动组装。

**优点**：
- Xcode 原生支持 iOS App Target → 自动生成完整 `.app` bundle（Info.plist、PkgInfo、_CodeSignature/ 等）
- ⌘R 一键构建 + 安装 + 启动，调试体验完整
- 代码签名自动处理（模拟器 ad-hoc 签名）
- iOS 开发行业标准做法，维护者无需理解自定义构建脚本
- `Package.swift` 无需修改，macOS `swift build` 不受影响
- `swift test` 不受影响

**缺点**：
- 引入 `.xcodeproj` 文件（`project.pbxproj` 不可人工编辑，需工具管理）
- 开发者需明确打开 `.xcodeproj` 而非 `Package.swift`
- 与 `.swiftpm/xcode/package.xcworkspace` 并存，需文档说明

**评估**：这是唯一能可靠生成 iOS `.app` bundle 的方案。SwiftPM 的 `executableTarget` 在 iOS 平台是已知限制，无法生成 `.app` bundle。引入最小 `.xcodeproj` 是最直接的修正。

---

### 方向 2：构建后脚本生成 .app bundle ❌ 不推荐

**原理**：保持 SwiftPM only，在 `swift build` 之后通过 shell 脚本手动组装 `.app` bundle 目录结构。

**优点**：
- 保持 SwiftPM only 架构

**缺点**：
- 脚本需手动创建目录、拷贝二进制、拷贝 Info.plist、生成 PkgInfo、执行 `codesign -s -`
- 构建产物路径依赖 Xcode DerivedData 结构，随 Xcode 版本变化，脆弱
- 无法与 Xcode ⌘R 集成——Xcode 的 Run action 不会调用自定义脚本
- `simctl install` 需手动执行，开发体验差
- 调试器无法正确附加到 `.app` bundle 内的进程
- 增量构建、缓存失效等问题需额外处理
- CI 环境需额外配置

**评估**：构建脚本方案无法与 Xcode 开发流程集成，开发体验和可维护性远逊于方案 1。仅在 SwiftPM only 是硬性约束时才考虑，但 PRD 已开放"如引入 xcodeproj 包装则可调整"。

---

### 方向 3：xcodebuild + 自定义 scheme ❌ 不推荐

**原理**：利用 `xcodebuild` 的构建能力，配合 SwiftPM 自动生成的 Xcode project 生成 `.app` bundle。

**问题**：
- SwiftPM 自动生成的 Xcode project（`package.xcworkspace`）将 `executableTarget` 视为命令行工具 target，不配置为 iOS App Target
- 因此 `xcodebuild build` 同样不产生 `.app` bundle
- 若要使 `xcodebuild` 产生 `.app` bundle，仍需修改 target 类型或添加构建后处理——退化为方案 2

**评估**：此方案无法独立解决问题，必须结合方案 1 或方案 2，无独立价值。

---

### 方向 4：其他方案 — XcodeGen 声明式生成 ✅ 配合方案 1 使用

**原理**：使用 XcodeGen 工具从 YAML 声明文件生成 `.xcodeproj`，代替手动创建。

**优点**：
- `project.yml` 人类可读、可 diff、可 code review
- 可随时重新生成 `.xcodeproj`，不怕损坏
- 配置即文档，所有构建设置一目了然
- CI 环境可自动化

**缺点**：
- 引入 XcodeGen 工具依赖（`brew install xcodegen`）
- 团队成员需安装

**评估**：XcodeGen 是方案 1 的最佳实现方式。`project.yml` 仅约 40 行，远比 `project.pbxproj`（数千行）可维护。推荐作为方案 1 的首选实施手段，手动创建 `.xcodeproj` 作为备选。

---

## 选定方案

**方案 1（最小 Xcode Project 包装）+ XcodeGen 声明式生成**

核心策略：
1. **`Package.swift` 不做任何修改** — JotJotApp 保持 `executableTarget`，macOS `swift build` 不受影响
2. **创建 `project.yml`** — XcodeGen 声明文件，定义 iOS App Target
3. **生成 `JotJot.xcodeproj`** — 由 XcodeGen 生成，提交到 git
4. **iOS App Target 直接编译 `Sources/JotJotApp/*.swift`** — 不依赖 SwiftPM 的 JotJotApp 可执行产品
5. **iOS App Target 依赖 SwiftPM 的 JotJotCore 和 JotJotIntents 库产品** — 模块依赖通过本地包解析

---

## 涉及模块

| 模块 | 文件 | 处理方式 | 说明 |
| --- | --- | --- | --- |
| SwiftPM package 声明 | `Package.swift` | **不修改** | JotJotApp 保持 `executableTarget`，macOS 构建不受影响 |
| App 入口 | `Sources/JotJotApp/JotJotApp.swift` | **不修改** | `@main public struct JotJotApp: App` 由 iOS App Target 直接编译 |
| App 根界面 | `Sources/JotJotApp/AppShellView.swift` | **不修改** | 同上 |
| App 其他源文件 | `Sources/JotJotApp/*.swift`（10 个文件） | **不修改** | 全部由 iOS App Target 直接编译 |
| Info.plist | `Sources/JotJotApp/Info.plist` | **不修改** | 由 Xcode 通过 `INFOPLIST_FILE` 引用 |
| 核心模块 | `Sources/JotJotCore/*.swift` | **不修改** | 作为 SwiftPM library product 被 iOS App Target 链接 |
| Intents 模块 | `Sources/JotJotIntents/*.swift` | **不修改** | 同上 |
| 测试模块 | `Tests/JotJotCoreTests/*.swift` | **不修改** | `swift test` 不受影响 |
| XcodeGen 声明 | `project.yml` | **新增** | 定义 iOS App Target 配置 |
| Xcode 项目 | `JotJot.xcodeproj/` | **新增** | 由 XcodeGen 生成，提交 git |

---

## 数据结构

### project.yml 完整内容

```yaml
name: JotJot
options:
  bundleIdPrefix: com.jotjot
  deploymentTarget:
    iOS: "17.0"
  xcodeVersion: "15.0"
  createIntermediateGroups: true
  generateEmptyDirectories: true

packages:
  JotJot:
    path: .

targets:
  JotJotApp:
    type: application
    platform: iOS
    deploymentTarget:
      iOS: "17.0"
    sources:
      - path: Sources/JotJotApp
        excludes:
          - Info.plist
    dependencies:
      - package: JotJot
        product: JotJotCore
      - package: JotJot
        product: JotJotIntents
    settings:
      base:
        INFOPLIST_FILE: Sources/JotJotApp/Info.plist
        PRODUCT_BUNDLE_IDENTIFIER: com.jotjot.JotJotApp
        PRODUCT_NAME: JotJotApp
        SWIFT_VERSION: "5.9"
        GENERATE_INFOPLIST_FILE: NO
        MARKETING_VERSION: "1.0"
        CURRENT_PROJECT_VERSION: "1"
        CODE_SIGN_STYLE: Automatic
        CODE_SIGN_IDENTITY: "-"
        CODE_SIGN_IDENTITY[sdk=macosx*]: ""
        INFOPLIST_KEY_UIApplicationSceneManifest_Generation: YES
        INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents: YES
        INFOPLIST_KEY_UILaunchScreen_Generation: YES
    scheme:
      testTargets:
        - JotJotCoreTests
```

### 关键设计决策说明

| 决策 | 选择 | 理由 |
| --- | --- | --- |
| JotJotApp target 类型 | `application`（非 `executableTarget`） | 唯一能生成 `.app` bundle 的 Xcode target 类型 |
| 源文件引用方式 | `Sources/JotJotApp` 目录引用，排除 `Info.plist` | 源文件留在原位，Xcode 通过相对路径引用；Info.plist 不应编译为源文件 |
| 依赖方式 | 本地 SwiftPM package 的 library 产品 | JotJotCore 和 JotJotIntents 作为框架链接，不依赖 SwiftPM 的 JotJotApp 可执行产品 |
| Info.plist 处理 | `INFOPLIST_FILE` + `GENERATE_INFOPLIST_FILE: NO` | 使用已有 Info.plist，禁止 Xcode 自动生成 |
| 代码签名 | `CODE_SIGN_IDENTITY: "-"`（ad-hoc） | 模拟器仅需 ad-hoc 签名；macOS 构建（通过 SwiftPM）不受影响 |
| `@main` 入口 | 由 JotJotApp library 中的 `JotJotApp.swift` 提供 | 不创建额外的 `@main` 文件，避免重复入口冲突 |

---

## 接口 / 组件设计

本次无业务接口变化，也不新增组件。

### 工程接口变化

| 变化 | 说明 |
| --- | --- |
| 新增 `JotJot.xcodeproj` | iOS App Target，类型 `application`，平台 `iOS` |
| 新增 `project.yml` | XcodeGen 声明文件 |
| 开发者工作流变化 | iOS 开发打开 `JotJot.xcodeproj`；macOS / 命令行仍用 `Package.swift` |

### 编译模型说明

**iOS 构建（通过 `.xcodeproj`）**：

```
JotJotApp (iOS App Target)
├── Compile Sources: Sources/JotJotApp/*.swift (10 个文件)
├── Link Frameworks: JotJotCore, JotJotIntents (from local SwiftPM package)
├── Info.plist: Sources/JotJotApp/Info.plist (Xcode 复制到 .app bundle)
├── Code Signing: ad-hoc (codesign -s -)
└── Output: JotJotApp.app/
    ├── Info.plist
    ├── JotJotApp              (可执行文件)
    ├── Frameworks/
    │   ├── JotJotCore.framework/
    │   └── JotJotIntents.framework/
    ├── _CodeSignature/
    │   └── CodeResources
    └── PkgInfo
```

**macOS 构建（通过 SwiftPM，不涉及 `.xcodeproj`）**：

```
swift build → .build/debug/JotJotApp (裸可执行文件)
- -sectcreate __TEXT __info_plist Info.plist 仍生效
- macOS 不需要 .app bundle，裸二进制可直接运行
```

### 保持不变

- `LedgerAppStore` 的 `@StateObject` 创建与 `.environmentObject(store)` 注入
- `AppShellView` 的根视图结构、Tab、页面入口和可访问性行为
- `JotJotCore` 与 `JotJotIntents` 的 public API
- 存储路径、UserDefaults key、通知名、App Intent 定义和解析逻辑
- `JotJotApp` 的 `@main public struct JotJotApp: App` 入口声明
- `-sectcreate` 链接器标志（SwiftPM macOS 构建仍使用）

---

## 改动步骤

### 步骤 1：安装 XcodeGen

```bash
brew install xcodegen
```

如无法安装 XcodeGen，参见下方"备选：手动创建 .xcodeproj"章节。

### 步骤 2：创建 project.yml

在项目根目录创建 `project.yml`，内容见上方"project.yml 完整内容"章节。

**文件路径**：`/Users/ericchen/Code/GitHub/JotJot/project.yml`

### 步骤 3：生成 .xcodeproj

```bash
cd /Users/ericchen/Code/GitHub/JotJot
xcodegen generate
```

预期输出：`⚙  Generating plists...` `⚙  Generating project...` `⚙  Writing project...` `Created project at /Users/ericchen/Code/GitHub/JotJot/JotJot.xcodeproj`

### 步骤 4：验证 .xcodeproj

1. 打开 `JotJot.xcodeproj`
2. 确认 Target `JotJotApp` 存在，类型为 iOS App
3. 确认 Build Phases → Compile Sources 包含 `Sources/JotJotApp/` 下所有 `.swift` 文件（10 个）
4. 确认 Build Phases → Compile Sources 不包含 `Info.plist`
5. 确认 Build Phases → Link Binary With Libraries 包含 `JotJotCore` 和 `JotJotIntents`
6. 确认 Build Settings → Info.plist File = `Sources/JotJotApp/Info.plist`
7. 确认 Build Settings → Product Bundle Identifier = `com.jotjot.JotJotApp`
8. 确认 Build Settings → Generate Info.plist File = No
9. 确认无自动生成的 `JotJotAppApp.swift` 或 `ContentView.swift`（XcodeGen 不会创建这些）

### 步骤 5：构建并运行 iOS 模拟器

1. 在 Xcode 中选择 `JotJotApp` scheme
2. 选择 iOS Simulator 目标设备（如 iPhone 16, iOS 17.x）
3. 按 ⌘R 构建并运行
4. 验证 App 出现在模拟器主屏幕
5. 点击图标启动，进入 AppShellView
6. 控制台无 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误

### 步骤 6：验证 .app bundle 结构

```bash
# 查找构建产物
find ~/Library/Developer/Xcode/DerivedData/JotJot-*/Build/Products/Debug-iphonesimulator -name "JotJotApp.app" -type d

# 检查 bundle 内容
APP_PATH=$(find ~/Library/Developer/Xcode/DerivedData/JotJot-*/Build/Products/Debug-iphonesimulator -name "JotJotApp.app" -type d | head -1)
ls -la "$APP_PATH"

# 验证 Info.plist
plutil -p "$APP_PATH/Info.plist"

# 验证 simctl 可识别
xcrun simctl listapps booted | grep -A5 "com.jotjot.JotJotApp"
```

期望：
- `JotJotApp.app/` 目录存在
- 内含 `Info.plist`、`JotJotApp` 可执行文件、`PkgInfo`、`_CodeSignature/CodeResources`
- `Info.plist` 包含 `CFBundleIdentifier = com.jotjot.JotJotApp`
- `simctl listapps` 输出包含 `com.jotjot.JotJotApp`

### 步骤 7：验证回归

```bash
# macOS 构建
swift build

# 核心测试
swift test

# 确认 JotJotApp 可执行产品仍存在（macOS）
ls -la .build/debug/JotJotApp
```

### 步骤 8：提交改动

```bash
git add project.yml JotJot.xcodeproj/
git commit -m "feat: add minimal Xcode project for iOS .app bundle generation"
```

---

## 备选：手动创建 .xcodeproj

如无法安装 XcodeGen，可手动创建：

1. Xcode → File → New → Project → iOS → App
2. Product Name: `JotJotApp`，Organization Identifier: `com.jotjot`
3. Interface: SwiftUI，Language: Swift
4. 保存到 `/Users/ericchen/Code/GitHub/JotJot/`（不创建 git repo）
5. 删除自动生成的 `JotJotAppApp.swift`（含 `@main`）和 `ContentView.swift`
6. 删除自动生成的 `JotJotApp/` 目录（含 Info.plist 等）
7. 添加本地 SwiftPM 包：File → Add Package Dependencies → Add Local → 选择项目根目录
8. 链接 `JotJotCore` 和 `JotJotIntents` 到 App Target
9. 将 `Sources/JotJotApp/*.swift` 文件添加到 App Target 的 Compile Sources（不包含 Info.plist）
10. Build Settings 设置：
    - `INFOPLIST_FILE` = `Sources/JotJotApp/Info.plist`
    - `GENERATE_INFOPLIST_FILE` = `No`
    - `PRODUCT_BUNDLE_IDENTIFIER` = `com.jotjot.JotJotApp`
    - `SWIFT_VERSION` = `5.9`
    - `IPHONEOS_DEPLOYMENT_TARGET` = `17.0`

---

## 风险点

### 高风险

1. **JotJotApp 源文件双重编译**：`Sources/JotJotApp/*.swift` 同时被 SwiftPM（作为 `executableTarget`）和 Xcode App Target（作为 `application`）编译。但两者不会同时执行——iOS 构建走 `.xcodeproj`，macOS 构建走 SwiftPM。Xcode 构建 App Target 时，仅编译 App Target 的源文件 + 依赖的 SwiftPM 库产品，不会触发 SwiftPM 的 `JotJotApp` executable target 编译（因无依赖关系）。**风险可接受**。

2. **`@main` 冲突**：若 App Target 误含多个 `@main` 声明（如忘记删除自动生成的入口文件），编译会报错。解决方案：确保 App Target 仅包含来自 `Sources/JotJotApp/JotJotApp.swift` 的 `@main`，无其他入口文件。XcodeGen 的 `project.yml` 中 `sources` 配置仅引用 `Sources/JotJotApp` 目录，不会引入额外文件，天然无此问题。

3. **本地 SwiftPM 包的解析**：`.xcodeproj` 和 `Package.swift` 位于同一目录。Xcode 打开 `.xcodeproj` 时，同时解析 `Package.swift` 作为本地包依赖。需确保 Xcode 正确识别包产品（`JotJotCore`、`JotJotIntents` 为 library products，`JotJotApp` 为 executable product）。App Target 仅链接 library products，不链接 executable product。

### 中风险

4. **SwiftPM 与 Xcode 构建缓存冲突**：同一项目存在两种构建系统（SwiftPM 和 Xcode），可能因 DerivedData / `.build` 缓存导致构建异常。解决方案：iOS 开发时使用 `.xcodeproj`；macOS / 命令行使用 `swift build`。如遇缓存问题，清理 DerivedData（`rm -rf ~/Library/Developer/Xcode/DerivedData/JotJot-*`）或 `.build`（`swift package clean`）。

5. **Xcode scheme 中的测试目标**：`project.yml` 中 `testTargets` 引用 `JotJotCoreTests`，该 target 来自 SwiftPM 包。Xcode 需正确解析此引用。如遇问题，可通过 `swift test` 运行测试作为替代。

### 低风险

6. **XcodeGen 版本兼容**：不同版本的 XcodeGen 生成的 `.xcodeproj` 格式略有差异。建议使用最新稳定版（≥ 2.37）。`.xcodeproj` 提交到 git 后，即使团队成员未安装 XcodeGen 也可直接使用。

7. **Info.plist 双重存在**：iOS `.app` bundle 中，Info.plist 既存在于 bundle 根目录（由 Xcode 复制），也嵌入在可执行文件的 `__TEXT,__info_plist` section（来自 `-sectcreate` 链接器标志）。但 Xcode App Target 不使用 `-sectcreate`，因此 iOS 构建产物中 Info.plist 仅存在于 bundle 根目录，无双重问题。macOS SwiftPM 构建仍通过 `-sectcreate` 嵌入，与现有行为一致。

8. **增量构建**：修改 `Info.plist` 后，Xcode 能正确检测变更（因 `INFOPLIST_FILE` 被跟踪）。SwiftPM 的增量构建对 `-sectcreate` 引用的文件可能不检测变更（已知限制），需 `swift package clean` 后重新构建。

---

## 测试建议

### 必跑验证

1. **XcodeGen 生成验证**
   - 命令：`xcodegen generate`
   - 期望：成功生成 `JotJot.xcodeproj`，无报错

2. **Xcode 构建验证**
   - 在 Xcode 中打开 `JotJot.xcodeproj`
   - 选择 `JotJotApp` scheme + iOS Simulator
   - ⌘B 构建
   - 期望：编译链接成功

3. **iOS 模拟器运行验证**（核心验收项）
   - ⌘R 运行
   - 期望：App 出现在模拟器主屏幕，名称为 "JotJot"
   - 期望：点击图标启动，进入 AppShellView
   - 期望：控制台无 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误

4. **.app bundle 结构验证**
   - 检查构建产物目录中存在 `JotJotApp.app/`
   - 内含 `Info.plist`、可执行文件 `JotJotApp`、`PkgInfo`、`_CodeSignature/CodeResources`
   - `Info.plist` 中 `CFBundleIdentifier = com.jotjot.JotJotApp`

5. **simctl 验证**
   - `xcrun simctl listapps booted | grep com.jotjot.JotJotApp`
   - 期望：输出包含 bundle identifier 和有效路径

6. **触摸交互验证**
   - 在模拟器中操作 App 各 Tab（记账、统计、流水、预算）
   - 期望：触摸响应正常，无延迟

7. **核心测试回归**
   - 命令：`swift test`
   - 期望：`JotJotCoreTests` 全部通过

8. **macOS 构建回归**
   - 命令：`swift build`
   - 期望：编译链接成功
   - 命令：`.build/debug/JotJotApp`（可选）
   - 期望：macOS 上 App 可运行

### 模拟器重启验证

9. **持久安装验证**
   - 重启 iOS 模拟器（Device → Erase All Content and Settings... → 重新 ⌘R）
   - 期望：App 仍保留在主屏幕

### 缓存问题复验

如 Xcode 没有反映变更：

1. 关闭 Xcode
2. `rm -rf ~/Library/Developer/Xcode/DerivedData/JotJot-*`
3. 重新打开 `JotJot.xcodeproj`
4. 等待 index 完成后再次构建

---

## 回滚 / 兼容考虑

### 回滚方式

删除以下文件/目录即可回滚：
- `project.yml`
- `JotJot.xcodeproj/`

回滚后恢复原问题：iOS 模拟器主屏幕无 App 图标。macOS 构建不受影响（`Package.swift` 未修改）。

### 回滚影响

仅影响 iOS 模拟器调试体验，不影响 App 业务功能、macOS 构建、核心模块和测试。

### 兼容性

- **不修改** `Package.swift`，所有 SwiftPM 工作流（`swift build`、`swift test`、`swift package describe`）不受影响
- **不修改** 任何 Swift 源文件，业务逻辑、UI、存储、解析均无变化
- **不修改** `JotJotCore` 和 `JotJotIntents` 的 public API
- **不修改** 模块依赖关系
- **`CFBundleIdentifier` 值** `com.jotjot.JotJotApp` 与上一轮修复一致
- **上一轮改动保留**：`Sources/JotJotApp/Info.plist` 和 `-sectcreate` linkerSettings 不回滚
- **开发者工作流变化**：iOS 开发需打开 `JotJot.xcodeproj` 而非 `Package.swift`，需在 README 或团队文档中说明
- **CI/CD**：如 CI 使用 `swift build`，需增加 `xcodebuild` 或 `xcodegen generate + xcodebuild` 步骤

### 未来演进

- 若需真机运行：在 `.xcodeproj` 中配置开发者证书和 Provisioning Profile
- 若需 App Store 发布：在 `.xcodeproj` 中配置 Release 构建配置
- 若项目规模增大：可考虑将 JotJotApp 拆分为库模块 + App 入口，通过 Xcode 项目管理
- 若需完全移除 XcodeGen 依赖：手动维护 `.xcodeproj` 即可，`project.yml` 可删除

---

## 程序员 Agent 交接要求

程序员 agent 实施前需阅读：

- `docs/prd/fix-ios-simulator-app-missing-prd.md`
- `docs/dev/fix-ios-simulator-app-missing-dev.md`（本文档）

实施后需产出：

1. `project.yml` 文件创建确认
2. `xcodegen generate` 执行结果
3. Xcode 构建验证结果（⌘B 是否成功）
4. iOS 模拟器运行验证结果（主屏幕是否出现 App 图标、是否可点击启动）
5. `.app` bundle 结构验证结果
6. `simctl listapps` 验证结果
7. `swift test` 回归验证结果
8. `swift build`（macOS）回归验证结果
9. 是否遇到 XcodeGen、包解析、缓存、签名或工具链限制类问题
10. 明确说明未修改 `Package.swift`、任何 Swift 源文件、业务逻辑、存储、解析、预算、统计和 App Intents

---

## 附录：关键文件路径

| 文件 | 路径 |
| --- | --- |
| Package.swift | `/Users/ericchen/Code/GitHub/JotJot/Package.swift` |
| project.yml（新增） | `/Users/ericchen/Code/GitHub/JotJot/project.yml` |
| JotJot.xcodeproj（新增） | `/Users/ericchen/Code/GitHub/JotJot/JotJot.xcodeproj/` |
| JotJotApp 入口 | `/Users/ericchen/Code/GitHub/JotJot/Sources/JotJotApp/JotJotApp.swift` |
| Info.plist | `/Users/ericchen/Code/GitHub/JotJot/Sources/JotJotApp/Info.plist` |
| PRD 文档 | `/Users/ericchen/Code/GitHub/JotJot/docs/prd/fix-ios-simulator-app-missing-prd.md` |
| 上一轮开发方案 | `/Users/ericchen/Code/GitHub/JotJot/docs/dev/fix-bundleid-missing-dev.md` |
| 本文档 | `/Users/ericchen/Code/GitHub/JotJot/docs/dev/fix-ios-simulator-app-missing-dev.md` |
