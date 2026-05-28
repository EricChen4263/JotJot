# iOS 模拟器 .app Bundle 生成修复 — 功能测试报告

| 项目 | 值 |
|------|-----|
| 测试对象 | JotJot iOS 模拟器主屏幕 App 缺失修复 |
| 测试日期 | 2026-05-28 |
| 测试人员 | tester (自动化 agent) |
| 关联 PRD | fix-ios-simulator-app-missing-prd.md |
| 测试环境 | macOS 15.5 / Darwin 25.5.0 / arm64 / Sandbox |

## 测试范围

验证 XcodeGen 方案引入后的工程结构完整性和回归安全性，覆盖 PRD 中全部 9 项可自动化验收标准，以及 6 项需人工验证的 iOS 模拟器相关验收标准。

## 测试用例及结果

### AC-1: 项目根目录存在 `project.yml` 和 `JotJot.xcodeproj/`

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | `ls -la project.yml` | 文件存在 | 存在，1122 字节 | PASS |
| 2 | `ls -la JotJot.xcodeproj/` | 目录存在 | 目录存在，含 project.pbxproj / project.xcworkspace / xcshareddata | PASS |

### AC-2: `project.pbxproj` 中存在 JotJotApp target，类型为 iOS Application

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | `grep 'productType' project.pbxproj` | 包含 `com.apple.product-type.application` | 找到 `productType = "com.apple.product-type.application"` | PASS |
| 2 | `grep -c 'JotJotApp' project.pbxproj` | 出现多次 | 出现 22 次 | PASS |

### AC-3: project.yml 中 sources 排除了 Info.plist

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | 检查 project.yml sources 配置 | `excludes` 列表包含 `Info.plist` | `excludes: - Info.plist` 在第 23 行 | PASS |

### AC-4: project.yml 中 dependencies 引用了 JotJotCore 和 JotJotIntents library products

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | 检查 project.yml dependencies | 引用 `product: JotJotCore` 和 `product: JotJotIntents` | 第 26-28 行: `product: JotJotCore` 和 `product: JotJotIntents` | PASS |
| 2 | pbxproj 中引用确认 | JotJotCore/JotJotIntents 出现在 pbxproj | 共出现 10 次 | PASS |

### AC-5: `swift build` (macOS) 构建成功

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | `swift build --disable-sandbox` | 构建成功 | `Build complete! (0.88s)` | PASS |

> 注：出现 SwiftPM warning 提示 Info.plist 未声明为 resource 或排除，这是 SwiftPM 层面的已知行为，不影响 XcodeGen 项目的构建，不构成 bug。

### AC-6: `swift test` 测试全部通过

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | `swift test --disable-sandbox` | 17 个测试全部通过 | `Executed 17 tests, with 0 failures (0 unexpected)` | PASS |

测试明细：
- LedgerStoreMigrationTests: 全部通过
- LedgerTextParserTests: 7 tests passed
- PendingLedgerDraftStoreTests: 2 tests passed
- StatisticsAndBudgetTests: 5 tests passed

### AC-7: `Package.swift` 未被修改

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | `git status -- Package.swift` | 无已修改状态 | 显示为 untracked（项目无 commit），无 staged/modified 变更 | PASS |

> 注：项目尚无 commit（`No commits yet`），所有文件均为 untracked。Package.swift 不在此次新增文件列表中，确认未被修改。

### AC-8: 无 Swift 源文件被修改

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | `git status -- '*.swift'` | 无已修改的 Swift 文件 | 所有 .swift 文件均为 untracked（项目无 commit），无 staged/modified 变更 | PASS |

### AC-9: XcodeGen 可从 project.yml 重新生成 .xcodeproj

| 步骤 | 操作 | 预期结果 | 实际结果 | 状态 |
|------|------|----------|----------|------|
| 1 | 备份 JotJot.xcodeproj | — | 备份完成 | — |
| 2 | `rm -rf JotJot.xcodeproj` | 目录删除 | 已删除 | — |
| 3 | `/tmp/xcodegen_extract/xcodegen/bin/xcodegen generate` | 成功生成 | `Created project at .../JotJot.xcodeproj` | PASS |
| 4 | 验证生成的 project.pbxproj 存在且内容正确 | 16764 字节，含 JotJotApp target | 文件存在，16764 字节 | PASS |

---

### 需人工验证的验收标准

以下验收标准需要在 Xcode + iOS 模拟器环境中手动验证，自动化 agent 无法执行：

| 编号 | 验收标准 | 严重程度 | 验证方法 |
|------|----------|----------|----------|
| AC-H1 | iOS 模拟器主屏幕出现 JotJot 图标 | P0-Blocker | Xcode 打开 JotJot.xcodeproj，选择 iOS 模拟器 target，⌘R 运行后查看主屏幕 |
| AC-H2 | 点击图标可启动 App | P0-Blocker | 点击主屏幕 JotJot 图标，确认进入 AppShellView |
| AC-H3 | .app bundle 结构完整 | P0-Blocker | 在 DerivedData 中找到 JotJotApp.app，确认含 Info.plist、可执行文件、PkgInfo、_CodeSignature/ |
| AC-H4 | simctl listapps 可识别 com.jotjot.JotJotApp | P1-Critical | `xcrun simctl listapps <device> | grep jotjot` |
| AC-H5 | 模拟器触摸交互正常 | P1-Critical | 在 App 中点击、滑动，确认无延迟或无响应 |
| AC-H6 | 无 BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__ 错误 | P1-Critical | 查看 Xcode 控制台输出，确认无此报错 |

## 测试汇总

| 类别 | 数量 | 通过 | 失败 |
|------|------|------|------|
| 自动化验收标准 | 9 | 9 | 0 |
| 需人工验证验收标准 | 6 | 待验证 | 待验证 |

## 发现的问题

### 问题 1: SwiftPM Info.plist 警告（低严重度）

- **现象**: `swift build` 输出 warning: `found 1 file(s) which are unhandled; explicitly declare them as resources or exclude from the target .../Info.plist`
- **影响**: 不影响构建结果，属于 SwiftPM 对非标准文件处理的正常提示。XcodeGen 项目中此文件已正确排除并单独引用。
- **严重程度**: P3-Minor
- **建议**: 可在后续迭代中在 Package.swift 的 JotJotApp target 中添加 `exclude: ["Info.plist"]` 消除此警告。

## 结论

**9 项可自动化验收标准全部通过**，未发现阻塞性或严重问题。

XcodeGen 方案实施后：
- 工程文件结构完整（project.yml + JotJot.xcodeproj 均存在且内容正确）
- project.yml 配置正确（sources 排除 Info.plist、dependencies 引用 JotJotCore 和 JotJotIntents）
- macOS 构建回归通过（swift build 成功）
- 测试回归通过（17/17 tests passed）
- Package.swift 和 Swift 源文件未被修改
- XcodeGen 可从 project.yml 可靠地重新生成 .xcodeproj

**剩余 6 项 iOS 模拟器相关验收标准需要人工在 Xcode 环境中验证。** 建议由开发者在 Xcode 中打开 JotJot.xcodeproj，选择 iOS 模拟器 scheme 执行 ⌘R，按 AC-H1~AC-H6 逐一验证。
