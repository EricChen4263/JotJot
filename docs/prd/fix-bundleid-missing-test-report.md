# CFBundleIdentifier 缺失修复 — 功能测试报告

| 项目 | 信息 |
|------|------|
| 项目名称 | JotJot |
| 测试对象 | CFBundleIdentifier 缺失修复 |
| 测试日期 | 2026-05-27 |
| 测试人员 | tester (自动化) |
| 测试环境 | macOS Darwin 25.5.0 (arm64), SwiftPM 5.9+ |

---

## 1. 测试范围

根据 `fix-bundleid-missing-prd.md` 的验收标准，本次测试覆盖以下内容：

- Info.plist 文件内容合规性
- 构建产物二进制中 CFBundleIdentifier 嵌入验证
- swift build 命令行构建
- swift test (JotJotCoreTests) 通过性
- Package.swift 中 JotJotApp target 类型验证
- macOS 目标构建不受影响
- 业务逻辑、UI、存储、解析、预算、统计、App Intents 未被修改

**不在本报告范围内（需人工验证）：**

- 验收标准第 2 条：iOS 模拟器运行后控制台不再出现 `BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__` 错误
- 验收标准第 3 条：App 在 iOS 模拟器中触摸交互正常

---

## 2. 测试用例与结果

### TC-01: Info.plist 文件存在且内容合规

| 项目 | 结果 |
|------|------|
| 文件路径 | `Sources/JotJotApp/Info.plist` |
| CFBundleIdentifier | `com.jotjot.JotJotApp` (非空、反向域名格式合规) |
| CFBundleExecutable | `JotJotApp` |
| CFBundleName | `JotJot` |
| CFBundlePackageType | `APPL` |
| CFBundleShortVersionString | `1.0` |
| CFBundleVersion | `1` |
| CFBundleInfoDictionaryVersion | `6.0` |
| CFBundleDevelopmentRegion | `zh-Hans` |

**结果：通过**

---

### TC-02: 构建产物二进制中包含 CFBundleIdentifier

验证方法：使用 `otool` 和 `strings` 检查构建产物。

- `otool -l` 确认二进制包含 `__TEXT,__info_plist` section（size=0x2c3=707 bytes）
- `strings` 提取确认二进制中嵌入：
  ```
  <key>CFBundleIdentifier</key>
  <string>com.jotjot.JotJotApp</string>
  ```
- 同时嵌入的其他键：`CFBundleExecutable`、`CFBundleName`、`CFBundlePackageType`、`CFBundleShortVersionString`、`CFBundleVersion`

**结果：通过**

---

### TC-03: swift build 命令行构建成功

执行命令：`swift build --disable-sandbox`

结果：`Build complete!`，退出码 0，无编译错误。

**注意：** 存在一条 warning：

```
'jotjot': found 1 file(s) which are unhandled; explicitly declare them as resources or exclude from the target
    /Users/ericchen/Code/GitHub/JotJot/Sources/JotJotApp/Info.plist
```

此 warning 表示 SwiftPM 将 Info.plist 视为未处理的资源文件。因为 Info.plist 通过 linkerSettings `-sectcreate` 方式嵌入二进制（不走 SwiftPM 资源机制），所以该 warning 是预期行为，不影响功能。但建议后续考虑在 `Package.swift` 的 `executableTarget` 中添加 `exclude: ["Info.plist"]` 消除此 warning。

**结果：通过（附 warning，非阻塞）**

---

### TC-04: JotJotCoreTests 全部通过

执行命令：`swift test --disable-sandbox`

结果：17/17 测试全部通过，0 failures。

| 测试套件 | 测试数 | 结果 |
|----------|--------|------|
| LedgerStoreMigrationTests | 3 | 全部通过 |
| LedgerTextParserTests | 7 | 全部通过 |
| PendingLedgerDraftStoreStoreTests | 2 | 全部通过 |
| StatisticsAndBudgetTests | 5 | 全部通过 |

**结果：通过**

---

### TC-05: Package.swift 中 JotJotApp 仍为 executableTarget

验证：`Package.swift` 第 23 行使用 `.executableTarget(name: "JotJotApp", ...)`，target 类型未改变。

products 声明中：`.executable(name: "JotJotApp", targets: ["JotJotApp"])`，产品类型为 executable。

**结果：通过**

---

### TC-06: macOS 目标构建不受影响

执行命令：`swift build --disable-sandbox --arch arm64`

结果：`Build complete!`，退出码 0，构建成功。

验证说明：macOS 平台不受 BackboardServices 影响，Info.plist 嵌入通过 linker flag 实现，对所有平台统一生效，不会引入 macOS 特定问题。

**结果：通过**

---

### TC-07: 业务逻辑、UI、存储、解析、预算、统计和 App Intents 未被修改

验证方法：

1. **JotJotCore 源文件**：仅包含 8 个 `.swift` 文件，均未包含 `Info.plist`、`CFBundleIdentifier`、`sectcreate` 等修复相关引用
2. **JotJotIntents 源文件**：仅包含 1 个 `.swift` 文件，未包含修复相关引用
3. **JotJotApp Swift 源文件**：11 个 `.swift` 文件，未包含修复相关引用（Info.plist 为独立 XML 文件）
4. **测试文件**：4 个测试文件，未包含修复相关引用
5. **本次变更仅涉及**：`Sources/JotJotApp/Info.plist`（新增）和 `Package.swift`（添加 linkerSettings）

核心模块代码无任何变更，单元测试 17/17 全部通过，间接证明业务逻辑无回归。

**结果：通过**

---

### TC-08: CFBundleIdentifier 格式合规性

验证值：`com.jotjot.JotJotApp`

正则验证：`^[a-zA-Z0-9][a-zA-Z0-9-]*(\.[a-zA-Z0-9][a-zA-Z0-9-]*)+$` 匹配成功。

格式符合反向域名规范，与 Package name `JotJot` / target name `JotJotApp` 保持一致。

**结果：通过**

---

## 3. 需人工验证项

| 编号 | 验收标准 | 原因 | 建议验证方法 |
|------|----------|------|-------------|
| HV-01 | iOS 模拟器运行后控制台不出现 BUNDLE_IDENTIFIER_FOR_CURRENT_PROCESS_IS_NIL__ 错误 | 需 Xcode + iOS 模拟器运行环境 | 在 Xcode 中选择 iOS 模拟器 scheme 运行 JotJotApp，检查控制台输出 |
| HV-02 | iOS 模拟器中触摸交互正常 | 需模拟器 GUI 交互 | 在模拟器中启动 App 后进行点击、滑动操作，验证响应正常 |

---

## 4. 测试结果汇总

| 编号 | 测试用例 | 严重程度 | 结果 |
|------|----------|----------|------|
| TC-01 | Info.plist 文件内容合规 | 阻塞 | 通过 |
| TC-02 | 构建产物嵌入 CFBundleIdentifier | 阻塞 | 通过 |
| TC-03 | swift build 构建成功 | 阻塞 | 通过（附 warning） |
| TC-04 | JotJotCoreTests 全部通过 | 阻塞 | 通过 |
| TC-05 | JotJotApp 仍为 executableTarget | 阻塞 | 通过 |
| TC-06 | macOS 目标构建不受影响 | 严重 | 通过 |
| TC-07 | 业务逻辑无回归 | 严重 | 通过 |
| TC-08 | CFBundleIdentifier 格式合规 | 一般 | 通过 |

**通过：8/8**

**失败：0/8**

---

## 5. 已知问题与建议

### 5.1 Warning：Unhandled file

**现象：** `swift build` 产生 warning：

```
'jotjot': found 1 file(s) which are unhandled; explicitly declare them as resources or exclude from the target
    /Users/ericchen/Code/GitHub/JotJot/Sources/JotJotApp/Info.plist
```

**严重程度：** 低（非阻塞）

**原因：** SwiftPM 将 `Sources/JotJotApp/Info.plist` 视为未处理的资源文件，因为该文件通过 linker flag（`-sectcreate`）嵌入二进制，不走 SwiftPM 的资源打包机制。

**建议修复：** 在 `Package.swift` 的 `executableTarget` 中添加 `exclude: ["Info.plist"]`：

```swift
.executableTarget(
    name: "JotJotApp",
    dependencies: ["JotJotCore", "JotJotIntents"],
    exclude: ["Info.plist"],
    linkerSettings: [
        .unsafeFlags([
            "-Xlinker", "-sectcreate",
            "-Xlinker", "__TEXT",
            "-Xlinker", "__info_plist",
            "-Xlinker", "Sources/JotJotApp/Info.plist"
        ])
    ]
)
```

### 5.2 linkerSettings 使用 .unsafeFlags

**说明：** `-sectcreate` linker flag 通过 `.unsafeFlags` 传递。这是 SwiftPM 中嵌入自定义 section 的标准做法，暂无更优替代方案。需注意：

- 使用 `.unsafeFlags` 的 target 不能被其他 package 依赖（本项目为可执行目标，不受此限制）
- 未来 SwiftPM 版本若支持原生 Info.plist 嵌入机制，应迁移至官方 API

---

## 6. 结论

CFBundleIdentifier 缺失修复的自动化测试全部通过。改动范围仅限于新增 `Info.plist` 文件和 `Package.swift` linkerSettings 配置，未修改任何业务逻辑代码。构建产物二进制中已正确嵌入 `CFBundleIdentifier = com.jotjot.JotJotApp`，格式合规。

存在一条非阻塞 warning（Info.plist unhandled file），建议通过添加 `exclude` 声明消除。

**验收标准自动化验证：7/9 通过（2 条需人工验证）。**

建议进行 HV-01 和 HV-02 人工验证后即可发布。
