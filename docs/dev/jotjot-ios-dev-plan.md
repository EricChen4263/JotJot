# JotJot iOS MVP 代码实施方案

角色：架构师 agent  
依据 PRD：`docs/prd/jotjot-ios-prd.md`  
目标平台：iOS，本地优先 MVP  
建议技术栈：SwiftUI + SwiftData + App Intents；Share Extension 作为后续可选扩展，当前 MVP 不承诺直接分享到 JotJot App。

## 1. 实施目标

基于 PRD，JotJot MVP 应实现一个本地优先的 iOS 自动/半自动记账应用。核心路径是用户主动授权触发：App 内快速输入、快捷指令/App Intent、Siri、分享文本、剪贴板文本提交。系统不能承诺后台静默读取第三方支付或银行通知，因此架构必须围绕用户主动提交文本、解析、确认、保存、统计和预算更新闭环设计。

MVP 不创建云端依赖，不上传原始通知文本，不接入银行或支付平台接口。所有账单、预算、解析偏好和原始文本默认保存在本地 SwiftData 容器中。

### 1.1 App 名称与内部命名边界

产品对外品牌已由策划 agent 确认为 `JotJot`，MVP 不另设中文显示名。根据最新需求，程序员 agent 应尽量将用户可见品牌和内部工程命名同步改为 `JotJot`，只对旧版已落盘数据和短期兼容入口保留迁移读取能力。

- App 安装后的显示名、首页首屏品牌标题、外部入口/系统限制说明、App Intent 描述、App Shortcuts 短语、Siri 示例短语、快捷指令交付文档和任何面向用户的产品说明，统一使用 `JotJot`。
- 快捷指令动作标题保持中文语义名：`记一笔消费`、`解析消费文本`；动作说明中如出现应用品牌，使用 `JotJot`。
- 用户可见文案不得再出现旧品牌名 `AutoLedger`，包括“已打开 ... 确认”“... 无法静默读取第三方银行/支付通知”等返回或说明文案。

内部工程命名建议同步调整：

- `Package.swift` package name：`JotJot`。
- Products：`JotJotCore`、`JotJotIntents`、`JotJotApp`。
- Targets：`JotJotCore`、`JotJotIntents`、`JotJotApp`、`JotJotCoreTests`。
- `Sources/AutoLedgerCore`、`Sources/AutoLedgerIntents`、`Sources/AutoLedgerApp` 分别重命名为 `Sources/JotJotCore`、`Sources/JotJotIntents`、`Sources/JotJotApp`；如已有 `Tests/AutoLedgerCoreTests`，同步重命名为 `Tests/JotJotCoreTests`。
- Swift imports 从 `import AutoLedgerCore` / `import AutoLedgerIntents` 调整为 `import JotJotCore` / `import JotJotIntents`。
- App 入口类型 `AutoLedgerApp` 改为 `JotJotApp`。
- Shortcuts provider 类型 `AutoLedgerShortcutsProvider` 改为 `JotJotShortcutsProvider`。
- 内部通知名改为 `JotJotPendingIntentTextDidChange`。
- 新持久化路径改为 `Application Support/JotJot/ledger.json`。
- 新 pending draft key 改为 `JotJot.pendingLedgerDraft`。

旧存储兼容和迁移原则：

- `JSONLedgerStore.defaultFileURL()` 应优先使用新路径 `Application Support/JotJot/ledger.json`。
- 首次读写时若新路径不存在、旧路径 `Application Support/AutoLedger/ledger.json` 存在，应尝试创建 `JotJot` 目录并迁移旧 JSON 到新路径。迁移成功后可保留旧文件作为备份，或在确认新文件可读后删除旧文件；MVP 建议保留旧文件，降低数据丢失风险。
- 若新旧路径同时存在，以新路径为准，不做自动合并，避免重复流水；测试报告需覆盖该分支。
- `UserDefaultsPendingLedgerDraftStore` 应优先读写新 key `JotJot.pendingLedgerDraft`；读取时若新 key 为空但旧 key `AutoLedger.pendingLedgerDraft` 存在，应读取旧草稿、写入新 key，并清理旧 key。
- 内部通知名切为 `JotJotPendingIntentTextDidChange` 即可；通知是进程内事件，不需要持久化迁移。若代码中有旧通知名监听残留，改名时一次性清除。
- Bundle identifier 是否同步改名取决于已有安装包状态：若尚未对外发布，建议同步改为 JotJot 命名；若已有 TestFlight/真机用户并需无缝升级，则 bundle identifier 不应轻易改，否则会变成新 App，无法直接继承容器数据。

## 2. 总体架构

建议采用分层结构：

- App 层：SwiftUI App 生命周期、Tab 导航、深链路、SwiftData 容器注入。
- Feature 层：首页快速记账、解析确认、流水明细、统计、预算、设置。
- Domain 层：账单实体、预算实体、解析结果、分类、来源、业务服务协议。
- Data 层：SwiftData Model、Repository、查询与聚合、重复检测。
- Parsing 层：本地规则解析器、分类器、商户偏好匹配、置信度计算。
- Intents 层：App Intent、App Shortcuts、Intent 返回结果与打开 App 路由。
- 分享文本路径：通过“分享文本记账”快捷指令接收分享表文本，再交给 App Intent 和主 App 确认流程。
- UI System 层：Nordic 风格颜色、字体、组件、可访问性辅助。

推荐目录：

```text
JotJot/
  JotJotApp.swift
  App/
    AppRouter.swift
    AppDeepLink.swift
    AppTheme.swift
  Features/
    Home/
    ConfirmEntry/
    Transactions/
    Statistics/
    Budgets/
    Settings/
  Domain/
    Models/
    Services/
    Parsing/
  Data/
    SwiftDataModels/
    Repositories/
    Migrations/
  Intents/
    CreateLedgerEntryIntent.swift
    ParseLedgerTextIntent.swift
    JotJotShortcutsProvider.swift
  ShareExtension/ (后续可选，当前 MVP 不创建)
  Resources/
```

当前仓库已有 SwiftPM 模块，程序员 agent 应优先在现有结构上做重命名和必要实现调整。架构上不建议将解析、持久化写入、SwiftUI View 逻辑混在 View 文件中。

## 3. 涉及模块

### 3.1 首页快速记账模块

职责：

- 显示一句话输入框和金额快速入口。
- 调用解析服务，将输入文本转为 `ParsedLedgerEntry`。
- 高置信度时展示可一键保存的确认结果。
- 金额缺失时阻止保存并提示补充。
- 保存成功后刷新明细、统计和预算数据。

关键视图：

- `HomeView`
- `QuickEntryInputView`
- `ParsedEntryPreviewView`
- `AmountOnlyEntrySheet`

### 3.2 解析确认模块

职责：

- 承接 App 内输入、分享文本、App Intent 深链路的解析结果。
- 展示金额、分类、商户、日期、备注、来源、原始文本。
- 允许用户编辑字段后保存。
- 取消时不创建流水。

关键视图：

- `ConfirmEntryView`
- `EntryEditForm`
- `OriginalTextDisclosureView`

### 3.3 流水明细模块

职责：

- 按时间倒序展示流水。
- 支持月份筛选、分类筛选、搜索商户/备注/金额。
- 支持编辑、删除、详情页。
- 显示来源和原始文本入口。

关键视图：

- `TransactionListView`
- `TransactionRowView`
- `TransactionDetailView`
- `TransactionEditorView`

### 3.4 统计模块

职责：

- 月度总支出、分类汇总、分类占比、与上月对比。
- 年度总支出、月份趋势、年度分类汇总。
- 分类维度的金额、笔数、趋势、主要商户。

建议使用 Swift Charts。如最低系统版本不覆盖 Swift Charts，则需策划确认是否降低图表复杂度或提高最低系统版本。

关键视图：

- `StatisticsView`
- `MonthlyStatsView`
- `YearlyStatsView`
- `CategoryStatsView`
- `SpendingChartView`

### 3.5 预算模块

职责：

- 设置自然月总预算。
- 设置分类月度预算。
- 根据流水实时计算使用进度、剩余金额、超支金额。
- 80% 和 100% 阈值展示克制状态。
- 未设置预算时展示空状态和创建入口。

关键视图：

- `BudgetView`
- `BudgetEditorView`
- `BudgetProgressRow`
- `BudgetEmptyStateView`

### 3.6 App Intents 与快捷指令模块

职责：

- 向快捷指令和 Siri 暴露记账动作。
- 接收文本、来源和保存策略。
- 返回解析摘要、保存结果或缺失字段说明。
- 需要确认时打开 App 的确认页。

关键类型：

- `CreateLedgerEntryIntent`
- `ParseLedgerTextIntent`
- `OpenConfirmEntryIntent`，如需要单独打开确认流程
- `JotJotShortcutsProvider`
- `LedgerIntentResult`

命名说明：旧 `AutoLedgerShortcutsProvider` 应改为 `JotJotShortcutsProvider`；其注册到系统的 App Shortcuts 文案和 Siri 短语必须通过 `JotJot` 或 `.applicationName` 呈现，前提是 App 显示名已配置为 `JotJot`。

### 3.7 分享文本快捷指令模块

职责：

- 通过“分享文本记账”快捷指令从系统分享菜单接收文本。
- 非文本输入提示无法解析。
- 长文本保留原文，传递给 App Intent 和主 App 确认。
- 打开主 App 进入确认页，并通过 UserDefaults pending draft 兜底跨进程 handoff。

需要能力：

- App Intent。
- 快捷指令分享表输入类型限制为文本。
- Share Extension、App Group、URL Scheme 或 Universal Link 均为后续可选扩展。

### 3.8 设置与隐私模块

职责：

- 配置快捷指令默认行为：直接保存或打开确认页。
- 配置是否保存原始文本。PRD 有待确认问题，MVP 建议默认保存并允许删除。
- 展示 iOS 限制说明：不能后台读取第三方通知，只支持用户授权触发路径。
- 管理分类偏好和商户分类学习结果。

## 4. 数据结构设计

### 4.1 TransactionRecord

SwiftData 主实体，表示一笔流水。

字段建议：

- `id: UUID`
- `amount: Decimal`
- `currencyCode: String`，默认 `CNY`
- `kind: TransactionKind`，MVP 默认 `expense`
- `categoryID: String`
- `merchant: String?`
- `transactionDate: Date`
- `note: String?`
- `source: EntrySource`
- `originalText: String?`
- `parserConfidence: Double`
- `dedupeFingerprint: String?`
- `createdAt: Date`
- `updatedAt: Date`
- `isDeleted: Bool`，可选；MVP 可物理删除，若未来需要恢复/同步再改软删除。

索引建议：

- `transactionDate`
- `categoryID`
- `source`
- `dedupeFingerprint`

### 4.2 BudgetRecord

表示预算设置。

字段建议：

- `id: UUID`
- `scope: BudgetScope`，`monthlyTotal` 或 `monthlyCategory`
- `categoryID: String?`
- `monthAnchor: Date?`，如预算固定自然月，可不存每月实例，只存规则。
- `amount: Decimal`
- `currencyCode: String`
- `isEnabled: Bool`
- `createdAt: Date`
- `updatedAt: Date`

MVP 建议预算规则按自然月实时计算，不为每月生成预算快照。预算中途修改后按最新预算值重新计算当月进度，符合 PRD。

### 4.3 MerchantCategoryPreference

用于“同一商户被用户修正过分类，后续优先沿用”。

字段建议：

- `id: UUID`
- `normalizedMerchant: String`
- `categoryID: String`
- `usageCount: Int`
- `lastUsedAt: Date`
- `createdAt: Date`
- `updatedAt: Date`

当用户保存或修改流水分类时更新。解析时优先级高于默认关键词分类。

### 4.4 PendingEntryDraft

用于跨入口待确认草稿，当前 MVP 覆盖 App Intent 打开确认页；Share Extension 为后续可选扩展。

字段建议：

- `id: UUID`
- `rawText: String`
- `source: EntrySource`
- `parsedAmount: Decimal?`
- `parsedCategoryID: String?`
- `parsedMerchant: String?`
- `parsedDate: Date?`
- `parsedNote: String?`
- `confidence: Double`
- `createdAt: Date`
- `expiresAt: Date?`

当前 MVP 使用 UserDefaults 持久化 App Intent pending draft 作为内存 handoff 之外的兜底。若后续增加 Share Extension，再评估 App Group 轻量 JSON 或共享容器，避免并发写数据库风险。

### 4.5 枚举

`TransactionKind`：

- `expense`
- `income`
- `refund`

MVP 只开放 `expense`。收入、退款字段预留但 UI 暂不暴露，避免未来迁移困难。需策划确认：MVP 是否只记录支出。

`EntrySource`：

- `manual`
- `shortcut`
- `siri`
- `share`
- `clipboard`
- `automation`

`BudgetScope`：

- `monthlyTotal`
- `monthlyCategory`

`ParseStatus`：

- `complete`
- `needsAmount`
- `needsConfirmation`
- `failed`

### 4.6 分类表

MVP 建议固定分类，后续再支持自定义分类。需策划确认：是否允许用户自定义分类。

默认分类：

- 餐饮
- 交通
- 购物
- 娱乐
- 住房
- 医疗
- 教育
- 旅行
- 数码
- 日用
- 其他

可将分类作为代码内静态定义，也可用 SwiftData `CategoryRecord` 存储。考虑 MVP 简洁和迁移，建议固定分类先作为静态配置，并使用稳定 `categoryID`。

## 5. 服务与接口设计

### 5.1 Repository

建议定义协议，方便测试和替换。

`TransactionRepository`：

- 创建流水。
- 更新流水。
- 删除流水。
- 按月份、分类、关键词查询流水。
- 检查疑似重复。

`BudgetRepository`：

- 读取预算规则。
- 保存或关闭预算。
- 查询分类预算。

`MerchantPreferenceRepository`：

- 根据商户查找偏好分类。
- 保存用户修正后的商户分类偏好。

### 5.2 LedgerEntryService

业务门面，供 SwiftUI、App Intent 和后续可选 Share Extension 导入流程调用。

职责：

- `parse(text:source:) -> ParsedLedgerEntry`
- `create(from parsed:) -> TransactionRecord`
- `createDirectly(text:source:policy:) -> LedgerCreateResult`
- `prepareDraft(text:source:) -> PendingEntryDraft`
- `confirmDraft(id:editedFields:) -> TransactionRecord`

关键规则：

- 金额缺失时不得创建流水。
- 分类缺失或低置信度时默认“其他”，但 `ParseStatus` 应能提示需要确认。
- 直接保存策略只允许在金额存在且整体置信度达到阈值时执行。
- 所有外部入口必须记录 `source`。

### 5.3 Parser

`LedgerTextParser` 本地规则解析器：

- 金额识别：支持 `32`、`32.5`、`￥32`、`¥32`、`32元`、`支付36.00元`。
- 多金额处理：识别“实付”“支付”“消费”“扣款”“交易金额”等上下文。无法判断时降置信度并要求确认。
- 日期识别：今天、昨天、前天、上周五、5月20日、2026-05-20。复杂自然语言可先支持高频表达。
- 商户提取：根据关键词、支付通知模板、金额前后文本和已知品牌词推断。
- 备注保留：无法结构化但有价值文本进入备注或原始文本。
- 退款/收入：MVP 可识别关键词但默认标记为需确认。需策划确认是否记录。

`CategoryClassifier`：

- 先查 `MerchantCategoryPreference`。
- 再查商户关键词，如星巴克、咖啡、美团、麦当劳 -> 餐饮；地铁、公交、滴滴 -> 交通。
- 再查文本关键词。
- 无匹配返回“其他”。

`DuplicateDetector`：

- 基于金额、日期、商户、原始文本 hash 生成 `dedupeFingerprint`。
- 发现相同 fingerprint 或近似重复时，确认页提示疑似重复。
- PRD 要求 MVP 至少避免明显重复造成困扰，建议直接保存路径也应先做重复检查，命中时改为打开确认。

### 5.4 统计聚合

`StatisticsService`：

- 月度总支出。
- 上月对比。
- 月度分类汇总。
- 年度月份趋势。
- 年度分类汇总。
- 分类下主要商户。

聚合可先用 SwiftData 查询后在内存计算。MVP 数据量较小足够；后续账单量变大再考虑预聚合表。

### 5.5 预算计算

`BudgetService`：

- 按自然月计算总预算进度。
- 按自然月和分类计算分类预算进度。
- 返回状态：未设置、正常、接近、超支。
- 阈值：`used / limit >= 0.8` 为接近，`> 1.0` 为超支。

预算计算必须监听流水创建、编辑、删除后的数据变化。SwiftUI 可通过 SwiftData query 或 ViewModel 刷新实现。

## 6. App Intent 与快捷指令交付设计

### 6.1 Intent 总体策略

MVP 至少提供一个核心 App Intent：`CreateLedgerEntryIntent`。为便于快捷指令搭建和调试，可再提供 `ParseLedgerTextIntent`。

Intent 需要支持两种保存策略：

- `directSave`：高置信度且金额存在时直接保存。
- `openConfirmation`：解析后打开 App 确认页。

PRD 待确认“默认行为是直接保存还是打开确认页”。架构建议默认 `openConfirmation`，降低误记账风险；用户可在设置中改为直接保存。需策划确认。

### 6.2 CreateLedgerEntryIntent

用途：

- 快捷指令、Siri、系统自动化提交消费文本并创建流水或打开确认。

参数：

- `text: String`，必填，消费描述或通知文本。
- `sourceHint: EntrySourceParameter`，可选，默认 `shortcut`。
- `saveMode: SaveModeParameter`，可选，`directSave` 或 `openConfirmation`。
- `openAppWhenNeeded: Bool`，默认 true。

返回值：

- 成功直接保存：`已记录：32 元 · 餐饮 · 星巴克`
- 需要确认：返回 `需要确认金额/分类，已打开 JotJot`，并触发打开 App。
- 金额缺失：返回 `未识别金额，请补充金额`，不得创建流水。
- 输入为空：返回 `没有可记账文本`。
- 疑似重复：返回 `可能已记录，请确认`，并打开 App。

内部流程：

1. 校验文本非空。
2. 调用 `LedgerEntryService.parse(text:source:)`。
3. 若金额缺失，返回失败说明。
4. 若 `saveMode == directSave` 且置信度高且无疑似重复，保存流水。
5. 否则创建 `PendingEntryDraft`，打开 App 确认页。
6. 返回面向 Siri/快捷指令的短文案。

### 6.3 ParseLedgerTextIntent

用途：

- 仅解析文本，不保存，用于调试、快捷指令分支判断或高级用户自定义流程。

参数：

- `text: String`
- `sourceHint: EntrySourceParameter`

返回值：

- `amount: Decimal?`
- `categoryName: String?`
- `merchant: String?`
- `dateText: String?`
- `confidenceSummary: String`
- `status: ParseStatusParameter`

注意：App Intents 返回复杂结构在快捷指令中的可用性有限。实现时可用 `IntentResult` 对话文本 + `ReturnsValue` 包装摘要字符串，复杂字段是否暴露需按实际 Xcode 能力调整。

### 6.4 OpenConfirmEntryIntent

用途：

- 可选。专门打开确认页，用于快捷指令先解析再确认的工作流。

参数：

- `text: String`
- `sourceHint: EntrySourceParameter`

返回值：

- `已打开 JotJot 确认`

若程序员 agent 判断一个 `CreateLedgerEntryIntent` 已足够覆盖，可不单独实现该 Intent。

### 6.5 App Shortcuts 暴露

`JotJotShortcutsProvider` 应注册短语，用户可见短语必须使用 JotJot：

- “用 JotJot 记账”
- “在 JotJot 记录消费”
- “记一笔消费”
- “记一笔午饭”

建议 App Shortcuts 对应：

- 记一笔消费：调用 `CreateLedgerEntryIntent`。
- 解析消费文本：调用 `ParseLedgerTextIntent`。

### 6.6 三种快捷指令接入

#### 从剪贴板记账

快捷指令步骤：

1. 获取剪贴板。
2. 如果剪贴板为空，显示“剪贴板没有可记账文本”并停止。
3. 调用 JotJot 的 `CreateLedgerEntryIntent`。
4. 参数：
   - `text` = 剪贴板文本。
   - `sourceHint` = `clipboard`。
   - `saveMode` = 用户选择的默认策略，建议初始为 `openConfirmation`。
5. 展示 Intent 返回文案。

App 落地：

- App 不主动监控剪贴板。
- 仅在用户运行快捷指令时处理剪贴板内容。
- 若文本过长，解析关键片段并在确认页保留原始文本入口。

#### 分享文本记账

后续可选路径 A：Share Extension。当前 MVP 未实现该路径，不承诺直接分享到 JotJot App。

1. 用户在短信、邮件、网页、支付记录中选择分享。
2. Share Extension 接收 `public.text`。
3. 扩展写入 App Group 临时草稿。
4. 扩展通过 URL Scheme 打开主 App。
5. 主 App 读取草稿并进入 `ConfirmEntryView`。

当前 MVP 接入路径 B：快捷指令分享表。

1. 快捷指令配置为接收分享表输入。
2. 输入类型限制为文本。
3. 调用 `CreateLedgerEntryIntent`。
4. 参数 `sourceHint = share`。

当前 MVP 交付 B，并在 UI 与用户文档中仅承诺“分享到快捷指令/分享文本记账”。Share Extension 是更原生但成本更高的后续方案，未实现前不得承诺直接分享到 JotJot App。

#### 语音/手动输入记账

快捷指令步骤：

1. 通过 Siri 语音或“询问输入”获取文本。
2. 用户取消则停止，不创建流水。
3. 调用 `CreateLedgerEntryIntent`。
4. 参数：
   - `text` = 语音转文本或手动输入。
   - `sourceHint` = `siri` 或 `shortcut`。
   - `saveMode` = 可默认 `directSave`，但低置信度自动打开确认。
5. Siri/快捷指令朗读或显示结果。

App 落地：

- 语音识别由快捷指令/Siri 完成，App 只接收文本。
- 金额缺失时返回“请补充金额”，不创建流水。

### 6.7 iOS 自动读取限制落地

架构明确不设计后台通知监听器，也不申请不存在或不适用的第三方通知读取权限。

可落地路径：

- 用户复制通知文本后运行剪贴板快捷指令。
- 用户分享短信、邮件、网页、支付记录文本到快捷指令或 JotJot。
- 用户通过 Siri 或快捷指令主动输入。
- 用户在 App 内粘贴文本。
- 用户在 iOS 允许的自动化条件下，经授权调用快捷指令。

产品内需要在设置或首次快捷指令说明中明确：JotJot 无法静默读取所有第三方银行/支付通知，所有外部文本记账均由用户触发。

## 7. UI/组件设计

### 7.1 导航

建议底部 Tab：

- 首页
- 明细
- 统计
- 预算
- 设置

首页必须优先显示快速记账输入。统计、流水、预算入口清晰，符合 PRD。

### 7.2 Nordic 视觉系统

建议：

- 使用系统背景色为基础，不做高饱和大面积色块。
- 浅色：近白、浅灰、低饱和蓝绿点缀。
- 暗色：系统深色背景、低亮度蓝绿点缀。
- 金额使用较强层级，但避免夸张装饰。
- 支持 Dynamic Type，图表和预算状态不能只靠颜色表达。

组件：

- `AmountText`
- `CategoryBadge`
- `SourceBadge`
- `BudgetProgress`
- `EmptyStateView`
- `ConfirmFieldRow`

## 8. 改动步骤

### 阶段 1：工程基础

1. 创建 iOS SwiftUI App 工程。
2. 配置 SwiftData ModelContainer。
3. 建立模块目录和基础 Theme。
4. 配置最低 iOS 版本。建议 iOS 17+，以便稳定使用 SwiftData 和 App Intents；如需支持 iOS 16，需策划确认并替换持久化方案。

### 阶段 2：数据层与领域层

1. 实现 `TransactionRecord`、`BudgetRecord`、`MerchantCategoryPreference`。
2. 实现 Repository 协议和 SwiftData 实现。
3. 实现基础查询：月份、分类、搜索。
4. 实现预算计算和统计聚合服务。

### 阶段 3：解析层

1. 实现金额解析。
2. 实现日期解析。
3. 实现商户和备注提取。
4. 实现分类关键词规则。
5. 实现商户分类偏好。
6. 实现重复检测。
7. 为 PRD 验收样例建立单元测试。

### 阶段 4：核心 UI

1. 首页快速输入与解析预览。
2. 解析确认页。
3. 流水列表、详情、编辑、删除。
4. 统计页。
5. 预算页。
6. 设置页。

### 阶段 5：App Intents 与快捷指令

1. 实现 `CreateLedgerEntryIntent`。
2. 实现 `ParseLedgerTextIntent`。
3. 注册 App Shortcuts。
4. 支持直接保存和打开确认。
5. 完成三种快捷指令配置说明。
6. 在真实设备或模拟器可用范围内验证快捷指令调用。

### 阶段 6：分享路径

1. 先验证快捷指令分享表路径。
2. 当前 MVP 仅承诺快捷指令分享表路径。
3. Share Extension、App Group 临时草稿交换和 URL Scheme 打开确认页均作为后续可选扩展。

### 阶段 7：验收与修正

1. 按 PRD 样例验证解析。
2. 验证金额缺失不创建流水。
3. 验证来源追踪。
4. 验证预算随流水变动。
5. 验证浅色/暗色和动态字体。
6. 验证快捷指令三条路径。

## 9. 风险点

- SwiftPM package/product/target/module 全量重命名会影响所有 `import`、target dependency、测试 target、Xcode scheme、CI 命令和 IDE 缓存；程序员 agent 应一次性完成并运行全量测试，避免半改名状态。
- App Shortcuts 与 App Intent 类型重命名可能影响用户已创建的快捷指令动作映射。若尚未发布，直接改名风险可接受；若已发布，应验证旧快捷指令在升级后的表现，并考虑保留兼容 Intent 或明确重新导入快捷指令。
- 持久化路径从 `Application Support/AutoLedger/ledger.json` 改为 `Application Support/JotJot/ledger.json` 有数据迁移风险；迁移失败不得覆盖或删除旧文件。
- Pending draft key 从 `AutoLedger.pendingLedgerDraft` 改为 `JotJot.pendingLedgerDraft` 时，如果旧 key 未读取清理，可能出现升级后待确认草稿丢失或重复弹出。
- Bundle identifier 若同步重命名，会导致 iOS 视为另一个 App，无法直接继承旧容器数据和快捷指令绑定；只有未发布或接受重装成本时才建议同步改。
- App Intents 在快捷指令中的复杂返回值能力有限，复杂解析结果可能需要降级为摘要文本 + 打开 App 确认。
- Share Extension 当前未实现；如后续增加，与主 App 共享 SwiftData 容器复杂度较高，建议通过 App Group 文件传递待确认草稿，避免并发写数据库风险。
- iOS 无法后台静默读取第三方通知，此限制必须在产品说明和快捷指令文档中明确，避免用户预期偏差。
- 本地规则解析对银行/支付通知模板覆盖有限，MVP 应先覆盖 PRD 样例和常见中文消费表达。
- 多金额文本可能误判实际支付金额，必须通过置信度和确认页兜底。
- 直接保存模式存在误记账风险，建议默认确认。需策划确认。
- SwiftData 要求较新的系统版本，若目标用户需要旧版 iOS，需改用 Core Data 或 SQLite。
- Decimal 在 SwiftData、App Intent 参数和图表展示中需要统一格式化，避免精度和本地化问题。
- 保存原始文本涉及隐私，必须提供删除能力；是否允许关闭保存需策划确认。
- 重复检测若过严会阻止正常重复消费，若过松会造成重复入账，MVP 只做明显重复提示更稳妥。

## 10. 测试建议

### 10.1 单元测试

- Package 重命名后 `swift test` 可发现并运行 `JotJotCoreTests`。
- 所有源码不再依赖 `AutoLedgerCore` / `AutoLedgerIntents` module import。
- 金额解析：整数、小数、人民币符号、`元`、支付通知表达。
- 日期解析：今天、昨天、5月20日、无日期默认今天。
- 分类解析：星巴克、午饭、地铁、未知文本。
- 多金额文本：实付、优惠、余额等场景。
- 金额缺失：返回 `needsAmount`，不得保存。
- 商户偏好：用户修正后同商户优先沿用新分类。
- 重复检测：相同金额、日期、商户、原始文本提示重复。

### 10.2 Repository 测试

- 创建、更新、删除流水。
- 按月份查询。
- 按分类筛选。
- 搜索商户、备注、金额。
- 预算规则保存和关闭。

### 10.3 UI 测试

- 首页输入“星巴克 32 今天”后展示可保存结果。
- 输入“昨天午饭36”保存后出现在对应日期。
- 输入“地铁 8 元”分类为交通。
- 金额缺失时无法保存。
- 编辑和删除流水后统计、预算同步变化。
- 预算达到 80% 和超过 100% 的状态展示。
- 浅色、暗色、动态字体下核心界面不遮挡。

### 10.4 App Intent/快捷指令测试

- 快捷指令 App 中动作归属显示为 JotJot，动作仍为 `记一笔消费`、`解析消费文本`。
- Siri 短语 `用 JotJot 记账`、`在 JotJot 记录消费` 可触发对应 App Shortcut。
- App Intent 描述、返回文案、需要确认文案中不出现 `AutoLedger`。
- 从剪贴板记账：空剪贴板、正常文本、无金额文本。
- 分享文本记账：文本输入、非文本输入、超长文本。
- 语音/手动输入记账：取消输入、空输入、正常输入。
- 直接保存模式：高置信度保存，低置信度打开确认。
- 来源字段正确记录为 `clipboard`、`share`、`siri`、`shortcut`。

### 10.5 隐私与边界测试

- 首次启动时，新路径不存在且旧 `Application Support/AutoLedger/ledger.json` 存在：应迁移到 `Application Support/JotJot/ledger.json`，记录可正常加载。
- 新旧 ledger 文件同时存在：应以新 `JotJot` 路径为准，不自动合并，避免重复入账。
- 旧 `AutoLedger.pendingLedgerDraft` 存在且新 key 不存在：应读取旧草稿、写入 `JotJot.pendingLedgerDraft` 或直接消费，并清理旧 key。
- 新内部通知 `JotJotPendingIntentTextDidChange` 能触发主 App 消费 pending draft。
- 删除流水时原始文本同步删除。
- 取消确认不创建流水。
- 重复提交同一通知文本有提示。
- 跨月补录归属正确月份。
- 预算中途修改后按最新预算实时计算。

## 11. 回滚与兼容考虑

- 数据模型首版必须使用稳定字段名和稳定分类 ID，避免早期迁移成本。
- 若 SwiftData 迁移出现问题，保留导出 JSON 的调试能力可降低数据丢失风险。
- App Intent 参数名发布后不宜频繁改动，否则会破坏用户已创建的快捷指令；新增参数应提供默认值。
- 快捷指令名称和 App Shortcut 短语应尽量稳定。
- Share Extension 当前不在 MVP 承诺内，不应影响 App Intent 和快捷指令分享表路径。
- 若直接保存策略导致误记账，可通过设置远端不可用时的本地开关切回默认确认；MVP 本地 App 可在版本更新中将默认策略调整为确认。
- 若未来增加云同步，需先设计数据冲突、原始文本隐私、重复检测跨设备策略，不应直接复用本地-only 假设。
- 若未来支持自定义分类，当前 `categoryID` 必须使用稳定字符串，避免统计历史断裂。

## 12. 需策划确认的问题

- MVP 是否只记录支出，还是需要同时开放收入、退款和转账？
- 分类列表是否固定，还是 MVP 就允许用户自定义分类？
- 快捷指令默认行为是直接保存，还是默认打开确认页？架构建议默认打开确认页。
- 是否每笔流水默认保存原始文本？是否提供“停止保存原始文本”的设置？
- 后续是否增加 Share Extension；当前 MVP 以快捷指令分享表覆盖“分享文本记账”。
- 最低 iOS 版本是否可定为 iOS 17+？若不能，需要调整 SwiftData 方案。
- 重复入账检测在 MVP 中是强拦截还是仅提示？
- App 名称已由 PRD 确认为 `JotJot`，MVP 不另设中文显示名；内部工程命名也按最新范围同步改为 `JotJot`，仅保留旧存储路径/key 的迁移读取能力。

## 13. 方案结论

该方案可以在当前空仓库基础上落地为 SwiftUI + SwiftData + App Intents 的本地 iOS MVP。架构重点是将解析和保存逻辑沉到 Domain/Data 层，确保 App 内输入、快捷指令、Siri、分享文本和剪贴板路径共用同一套规则；同时明确 iOS 平台限制，不设计不可落地的后台通知读取能力。MVP 最小闭环建议优先完成 App 内快速输入、App Intent、三条快捷指令、流水、统计、预算；完整 Share Extension 仅作为后续可选扩展。
