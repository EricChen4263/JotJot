# JotJot

一句话完成记账的 iOS 极简记账应用。通过自然语言解析、Siri 和快捷指令集成，让用户以最少动作完成主动或半自动入账，所有数据本地存储，不上传任何隐私信息。

---

## 核心功能

- **自然语言记账**：App 首页支持一句话输入，例如"星巴克 32 今天"或"昨天午饭 36"，自动解析金额、商户、日期和分类。
- **智能分类**：支持餐饮、交通、购物、娱乐、住房、医疗、教育、旅行、数码、日用、其他共 11 个分类，结合历史商户偏好自动归类。
- **确认流程**：解析置信度不足时进入可编辑确认页，用户核对后再保存；高置信度（≥ 0.78）且分类明确时支持直接保存。
- **Siri / 快捷指令集成**：提供两个 App Intent 动作——`记一笔消费`和`解析消费文本`，支持剪贴板记账、分享文本记账、语音记账三条主要快捷指令路径。
- **流水明细**：按时间倒序展示所有流水，支持按月份查看、按分类筛选，支持编辑和删除单笔流水。
- **月度 / 年度统计**：分类汇总支出、分类占比、月度趋势和年度对比。
- **预算管理**：支持月度总预算和分类预算，进度达到 80% 和超过 100% 时分别给出提示。
- **去重保护**：通过 `fingerprint`（金额 + 日期 + 商户 + 原始文本哈希）自动检测重复流水。
- **本地存储**：所有数据以 JSON 文件保存在设备本地，默认货币为人民币（CNY / `zh_CN`）。

---

## 技术栈与要求

| 项目 | 版本 / 要求 |
|------|-------------|
| 语言 | Swift 5.9 |
| UI 框架 | SwiftUI |
| 最低部署目标 | iOS 17+ / macOS 14+ |
| 包管理 | Swift Package Manager（三模块） |
| Xcode 项目生成 | XcodeGen（从 `project.yml` 生成） |
| Xcode 版本 | 15.0+ |

---

## 项目架构

项目由三个 SwiftPM 模块组成：

```
JotJotCore (library)
  — 领域模型、服务、存储，零 UI 依赖
  ├── LedgerModels.swift          — TransactionRecord, BudgetRecord, ParsedLedgerEntry 等数据模型
  ├── LedgerCategory.swift        — LedgerCategory 枚举 + CategoryClassifier（文本→分类）
  ├── LedgerTextParser.swift      — 自然语言解析：消费文本 → ParsedLedgerEntry
  ├── LedgerEntryService.swift    — CRUD 核心：解析、创建、去重、商户偏好
  ├── LedgerStore.swift           — LedgerStore 协议 + JSONLedgerStore + InMemoryLedgerStore
  ├── PendingLedgerDraftStore.swift — UserDefaults 草稿存储，用于 Siri Intent 交接
  ├── BudgetService.swift         — 预算进度计算与状态阈值
  └── StatisticsService.swift     — 月度/年度汇总、分类明细、趋势

JotJotIntents (library)
  — App Intents / Siri / 快捷指令集成
  └── JotJotIntents.swift         — CreateLedgerEntryIntent, ParseLedgerTextIntent,
                                     AppIntentHandoffCenter, JotJotShortcutsProvider

JotJotApp (executable)
  — SwiftUI 应用层
  ├── JotJotApp.swift             — @main 入口，注入 LedgerAppStore 环境对象
  ├── LedgerAppStore.swift        — @MainActor ObservableObject，封装 LedgerEntryService
  ├── AppShellView.swift          — 4 个 Tab：记账 | 统计 | 流水 | 预算
  ├── HomeView.swift              — 主输入界面：文本输入 → 解析 → 确认 → 保存
  ├── ConfirmEntryView.swift      — 可编辑确认 Sheet
  ├── StatisticsView.swift        — 月度/年度支出图表
  ├── TransactionListView.swift   — 流水列表
  ├── BudgetView.swift            — 预算管理与进度展示
  ├── TransactionDetailView.swift — 单笔流水详情/编辑
  └── AppTheme.swift              — 主题色板、通用视图组件
```

**数据流**：用户文本 → `LedgerTextParser.parse()` → `ParsedLedgerEntry` → 确认 UI → `LedgerEntryService.create()` → `JSONLedgerStore`（单文件快照存储）

---

## 构建与运行

本项目存在**两套并行的构建路径**，用途不同，请注意区分。

### 路径一：命令行（SwiftPM，macOS host）

适用于核心逻辑开发和 CI 验证，**不能**启动 iOS 模拟器上的真实 App。

```bash
# 编译所有目标
swift build

# 运行所有测试（JotJotCoreTests，共 17 个测试用例）
swift test

# 运行特定测试类
swift test --filter LedgerTextParserTests

# 若遇到沙箱/权限报错，使用以下命令规避：
CLANG_MODULE_CACHE_PATH="/tmp/clang-cache" swift test
```

### 路径二：Xcode + iOS 模拟器

这是唯一能构建和运行完整 iOS App 的方式。

**前置步骤：生成 `.xcodeproj`**

`.xcodeproj` 由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 根据 `project.yml` 生成，**不随仓库跟踪**（已列入 `.gitignore`）。首次克隆后必须手动生成：

```bash
# 安装 XcodeGen（若尚未安装）
brew install xcodegen

# 在项目根目录生成 .xcodeproj
xcodegen generate
```

之后每次修改 `project.yml`、`Sources/` 文件列表或构建配置后，需重新运行 `xcodegen generate`。

**运行 App**

1. 用 Xcode 打开 `JotJot.xcodeproj`（**不要**用 `Package.swift`）。
2. 选择 Scheme `JotJotApp` 和一个 iOS 模拟器。
3. 按 `Cmd+R` 构建并运行。

**清理缓存（若 Xcode 与 SwiftPM 缓存冲突）**

```bash
swift package clean
rm -rf ~/Library/Developer/Xcode/DerivedData/JotJot-*
```

---

## 测试

测试目标为 `JotJotCoreTests`，共 17 个测试用例，覆盖以下范围：

| 测试文件 | 覆盖范围 |
|----------|----------|
| `LedgerTextParserTests.swift` | 自然语言解析（金额、日期、商户、分类、置信度） |
| `StatisticsAndBudgetTests.swift` | 月度/年度统计、预算进度计算 |
| `LedgerStoreMigrationTests.swift` | 旧数据路径（AutoLedger→JotJot）迁移兼容 |
| `PendingLedgerDraftStoreTests.swift` | Siri 草稿存储及 UserDefaults key 迁移 |

当前没有针对 `JotJotIntents` 和 `JotJotApp` 的自动化测试目标。

---

## 数据存储

- **存储位置**：`Application Support/JotJot/ledger.json`（设备本地）
- **格式**：单文件 JSON 快照，包含流水记录、预算配置和商户偏好
- **默认货币**：人民币（CNY），数字格式化使用 `zh_CN` locale
- **数据迁移**：首次读取时自动从旧路径 `Application Support/AutoLedger/` 迁移数据（项目原名 AutoLedger）
- **隐私**：所有数据存储在本地，不上传任何通知或消费文本到外部服务

---

## 目录结构

```
JotJot/
├── Sources/
│   ├── JotJotCore/         — 核心业务逻辑（无 UI 依赖）
│   ├── JotJotIntents/      — App Intents / Siri 集成
│   └── JotJotApp/          — SwiftUI 应用
├── Tests/
│   └── JotJotCoreTests/    — 核心逻辑单元测试
├── docs/
│   ├── prd/                — 产品需求文档
│   ├── dev/                — 代码实施方案
│   └── shortcuts/          — 快捷指令交付说明
├── Package.swift           — SwiftPM 包定义
├── project.yml             — XcodeGen 配置（xcodeproj 生成源）
├── CLAUDE.md               — AI 开发环境说明
└── AGENTS.md               — 多 Agent 开发工作流约定
```

---

## 开发约定

本项目采用五 Agent 协作工作流（策划 / 架构师 / 程序员 / 测试 / 美术），详见 `AGENTS.md`。

产品需求文档位于 `docs/prd/`，代码实施方案位于 `docs/dev/`，快捷指令说明位于 `docs/shortcuts/`。

---

## 许可证

本仓库暂未声明开源许可证。
