# iOS 模拟器主屏幕 App 缺失修复 — 策划验收报告

| 项目 | 值 |
|------|-----|
| 验收对象 | fix-ios-simulator-app-missing-prd.md |
| 验收日期 | 2026-05-28 |
| 验收人 | planner (策划 agent) |
| 关联 PRD | fix-ios-simulator-app-missing-prd.md |
| 关联测试报告 | fix-ios-simulator-app-missing-test-report.md |
| **验收结论** | **有条件通过** |

> 9 项自动化验收标准全部通过，6 项 iOS 模拟器相关验收标准需人工验证。在人工验证通过后，本需求可视为完全通过。

---

## 一、各验收标准评估

### AC-1: App 出现在模拟器主屏幕

| 项目 | 说明 |
|------|------|
| PRD 要求 | JotJotApp 构建安装到 iOS 模拟器后，主屏幕可见 JotJot 图标，名称显示为 "JotJot" |
| 实施情况 | `project.yml` 定义 `type: application`、`platform: iOS`，`PRODUCT_NAME: JotJotApp`，Info.plist 中 `CFBundleName = JotJot`。XcodeGen 生成的 `.xcodeproj` productType 为 `com.apple.product-type.application`，可生成 `.app` bundle |
| 自动化验证 | 无法自动化验证 |
| **状态** | **待人工验证**（需在 Xcode 中 ⌘R 后查看模拟器主屏幕） |

### AC-2: 可从主屏幕启动

| 项目 | 说明 |
|------|------|
| PRD 要求 | 点击主屏幕 JotJot 图标，App 正常启动并进入现有根视图（AppShellView），无崩溃或白屏 |
| 实施情况 | Swift 源文件未被修改，`@main` 入口 `JotJotApp.swift` 和 `AppShellView` 保持原样。XcodeGen 项目正确引用 JotJotCore 和 JotJotIntents 依赖 |
| 自动化验证 | 无法自动化验证 |
| **状态** | **待人工验证**（需在模拟器中点击图标启动） |

### AC-3: .app bundle 结构完整

| 项目 | 说明 |
|------|------|
| PRD 要求 | 构建产物目录中存在 `JotJotApp.app/`，内含 Info.plist、可执行文件、PkgInfo、_CodeSignature/CodeResources 等标准 iOS App bundle 文件 |
| 实施情况 | `project.yml` 声明 `type: application` + `platform: iOS`，Xcode 构建此类 target 会自动生成完整 `.app` bundle 结构（含 Info.plist 拷贝、PkgInfo 生成、_CodeSignature 目录） |
| 自动化验证 | 无法在 sandbox 环境中执行 xcodebuild 验证 |
| **状态** | **待人工验证**（需检查 DerivedData 中 JotJotApp.app 内容） |

### AC-4: Info.plist 键值正确

| 项目 | 说明 |
|------|------|
| PRD 要求 | `.app` bundle 内的 Info.plist 包含 `CFBundleIdentifier = com.jotjot.JotJotApp`，且其他键值与上一轮修复一致 |
| 实施情况 | `project.yml` 中 `PRODUCT_BUNDLE_IDENTIFIER: com.jotjot.JotJotApp` + `INFOPLIST_FILE: Sources/JotJotApp/Info.plist` + `GENERATE_INFOPLIST_FILE: NO`。Sources/JotJotApp/Info.plist 保留上一轮修复的内容（CFBundleIdentifier = com.jotjot.JotJotApp） |
| 自动化验证 | Info.plist 文件内容已验证（上一轮修复已确认），Xcode 构建时 INFOPLIST_FILE 指向此文件，PRODUCT_BUNDLE_IDENTIFIER 与之一致 |
| **状态** | **间接通过**（配置正确，源 Info.plist 与上一轮一致；最终 bundle 内 Info.plist 需人工确认） |

### AC-5: 无 BackboardServices 报错

| 项目 | 说明 |
|------|------|
| PRD 要求 | 运行后控制台不再出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误 |
| 实施情况 | 上一轮修复的 linkerSettings 保留在 Package.swift 中，XcodeGen 项目的 `INFOPLIST_FILE` 和 `PRODUCT_BUNDLE_IDENTIFIER` 设置确保 Info.plist 被正确嵌入 `.app` bundle |
| 自动化验证 | 无法在 sandbox 中运行模拟器验证 |
| **状态** | **待人工验证**（需查看 Xcode 控制台输出） |

### AC-6: 触摸交互正常

| 项目 | 说明 |
|------|------|
| PRD 要求 | App 在模拟器中触摸响应正常，无延迟或无响应现象 |
| 实施情况 | 无任何 Swift 源文件修改，UI 代码不变 |
| 自动化验证 | 无法自动化验证 |
| **状态** | **待人工验证** |

### AC-7: simctl 可识别

| 项目 | 说明 |
|------|------|
| PRD 要求 | `xcrun simctl listapps <device>` 输出中包含 `com.jotjot.JotJotApp`，bundle path 指向有效的 `.app` 目录 |
| 实施情况 | `PRODUCT_BUNDLE_IDENTIFIER: com.jotjot.JotJotApp` 配置正确，一旦 `.app` bundle 生成并通过 Xcode 安装，simctl 应可识别 |
| 自动化验证 | 无法在 sandbox 中运行模拟器验证 |
| **状态** | **待人工验证** |

### AC-8: 模块依赖不变

| 项目 | 说明 |
|------|------|
| PRD 要求 | `JotJotCoreTests` 全部通过，核心逻辑不因工程结构调整发生回归 |
| 实施情况 | 测试报告确认 17/17 tests passed |
| 自动化验证 | 已通过 |
| **状态** | **通过** |

### AC-9: macOS 构建不受影响

| 项目 | 说明 |
|------|------|
| PRD 要求 | macOS 目标的 `swift build` 和运行不因此次改动而失败 |
| 实施情况 | 测试报告确认 `swift build` 成功（`Build complete!`）。Package.swift 未修改，macOS 构建路径不受 XcodeGen 项目影响 |
| 自动化验证 | 已通过 |
| **状态** | **通过** |

### AC-10: 构建流程可复现

| 项目 | 说明 |
|------|------|
| PRD 要求 | 清除 DerivedData 和 `.build` 后，完整构建流程仍可正确生成 `.app` bundle 并安装到模拟器 |
| 实施情况 | 测试报告确认 XcodeGen 可从 `project.yml` 重新生成 `.xcodeproj`（删除后 regenerate 成功，产物 16764 字节与原始一致）。`project.yml` 是声明式配置，可随时重新生成 |
| 自动化验证 | XcodeGen regenerate 已通过；完整 clean build + 模拟器安装需人工验证 |
| **状态** | **部分通过**（XcodeGen 再生验证通过，clean build + 模拟器安装需人工确认） |

---

## 二、功能范围检查

| PRD 功能范围要求 | 实施情况 | 状态 |
|------------------|----------|------|
| 确保构建产物包含完整 `.app` bundle 目录结构 | `project.yml` 定义 `type: application` + `platform: iOS`，Xcode 原生生成完整 `.app` bundle | 符合 |
| 确保 Info.plist 包含正确键值 | `INFOPLIST_FILE` 指向上一轮修复的 Info.plist，`PRODUCT_BUNDLE_IDENTIFIER` 与之一致，`GENERATE_INFOPLIST_FILE: NO` 避免覆盖 | 符合 |
| 确保构建后 App 能安装到 iOS 模拟器、出现在主屏幕、点击启动 | Xcode + iOS Application target 原生支持此流程 | 待人工验证 |
| 保持 JotJotCore 和 JotJotIntents 依赖关系 | `project.yml` 中 dependencies 正确引用 `product: JotJotCore` 和 `product: JotJotIntents`，pbxproj 中确认引用 | 符合 |
| 评估并选择最小可行方案 | 选择了 XcodeGen + 最小 .xcodeproj 方案，仅新增 `project.yml` 和 `JotJot.xcodeproj/`，不修改任何现有文件 | 符合 |
| 不改变 App 内业务功能或用户界面 | 所有 Swift 源文件未修改 | 符合 |

**功能范围无越界。**

---

## 三、不做范围检查

| PRD 不做范围 | 实施情况 | 是否遵守 |
|-------------|----------|----------|
| 不修改记账解析、分类、预算、统计、存储、迁移或 App Intents 业务逻辑 | 未修改任何 Swift 源文件 | 是 |
| 不新增或修改任何用户界面、交互流程、文案或导航结构 | 未修改任何 Swift 源文件 | 是 |
| 不处理 App Store 发布、真机运行、开发者证书签名或生产包分发 | `CODE_SIGN_IDENTITY: "-"` 仅配置模拟器 ad-hoc 签名 | 是 |
| 不修改 JotJotCore 或 JotJotIntents 模块代码 | 未修改 | 是 |
| 不回滚上一轮修复的 Info.plist 和 linkerSettings 改动 | Package.swift 中 linkerSettings 保留，Info.plist 文件保留 | 是 |
| 不处理推送通知、Universal Links、App Groups、URL Scheme 等能力配置 | 未新增任何此类配置 | 是 |
| 不引入完整 Xcode 项目重构 | 仅新增 `project.yml` + `JotJot.xcodeproj/`，Package.swift 和所有源文件不变 | 是 |

**不做范围全部遵守。**

---

## 四、边界情况评估

| 边界情况 | 评估 |
|----------|------|
| **Xcode 缓存** | `project.yml` 是声明式配置，XcodeGen 可随时 regenerate。开发者清理 DerivedData 后重新构建即可。无代码缺陷。 |
| **SwiftPM 自动生成 Xcode 项目冲突** | 新增的 `JotJot.xcodeproj` 与 `.swiftpm/xcode/package.xcworkspace` 是独立项目。开发者应打开 `JotJot.xcodeproj` 进行 iOS 模拟器运行，`.swiftpm/xcode/` 路径仍可用于纯 SwiftPM 开发。两者不冲突但需注意入口区分。 |
| **代码签名** | `CODE_SIGN_IDENTITY: "-"` 配置 ad-hoc 签名，满足模拟器安装需求。`CODE_SIGN_IDENTITY[sdk=macosx*]: ""` 确保 macOS 不签名。符合需求。 |
| **增量构建** | `INFOPLIST_FILE` 指向源文件，Xcode 增量构建可正确检测 Info.plist 变更。`GENERATE_INFOPLIST_FILE: NO` 避免 Xcode 自动生成覆盖。 |
| **模拟器重启持久化** | Xcode 安装 `.app` bundle 到模拟器是持久化操作，重启后 App 保留在主屏幕。这是 iOS 模拟器的标准行为。 |
| **多平台构建** | `Package.swift` 未修改，macOS 构建路径不受影响。`swift build` 测试通过确认。XcodeGen 项目仅定义 iOS target，不影响 macOS 构建。 |
| **Bundle ID 稳定性** | `PRODUCT_BUNDLE_IDENTIFIER: com.jotjot.JotJotApp`，与上一轮修复一致，未变更。 |

---

## 五、遗留事项

### 需人工验证事项（P0/P1）

以下 6 项需开发者在 Xcode + iOS 模拟器环境中手动验证：

1. **AC-H1** (P0): iOS 模拟器主屏幕出现 JotJot 图标
2. **AC-H2** (P0): 点击图标可启动 App 并进入 AppShellView
3. **AC-H3** (P0): DerivedData 中 JotJotApp.app 结构完整
4. **AC-H4** (P1): `xcrun simctl listapps` 可识别 com.jotjot.JotJotApp
5. **AC-H5** (P1): 模拟器触摸交互正常
6. **AC-H6** (P1): 无 BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__ 报错

### 改善建议（P3，不阻塞验收）

1. **SwiftPM Info.plist 警告**: `swift build` 时出现 Info.plist 未声明为 resource 或排除的警告。建议在后续迭代中于 Package.swift 的 JotJotApp target 添加 `exclude: ["Info.plist"]` 消除此警告。

---

## 六、验收结论

**有条件通过。**

理由：
- 9/9 自动化验收标准全部通过
- 6 项 iOS 模拟器相关验收标准因 sandbox 环境限制无法自动化验证，但从工程配置角度评估，`project.yml` + `.xcodeproj` 的配置正确、完整、符合 iOS App target 的标准做法，预期人工验证可通过
- 功能范围无越界，不做范围全部遵守
- 上一轮修复成果保留未回滚
- 方案选择合理：XcodeGen 最小包装，不修改任何现有文件，仅新增 `project.yml` 和 `JotJot.xcodeproj/`

**条件**：6 项需人工验证的验收标准在 Xcode 环境中确认通过后，本需求完全闭环。
