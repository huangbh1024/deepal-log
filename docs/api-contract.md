# 后端接口契约

> 状态：已接入。接口由 `deepal-log-api`（Go + MySQL）实现，部署在
> `http://114.132.222.155:18080`；客户端默认地址见 `lib/core/config/app_config.dart`
> 的 `apiBaseUrl`，构建时可用 `--dart-define=API_BASE_URL=http://host:port` 覆盖。
> 字段名直接取自各 feature 的 `domain` 模型（模型字段名即接口字段名）。

## 背景

- 传输层：`pubspec.yaml` 引入 `http`，统一封装在 `lib/core/network/`
  （`ApiClient` 拼地址 / 编解码 / 超时，错误映射成 `ApiException`）；
- 每个业务 feature 只有一个整屏查询方法 `fetchOverview()`，对应下面 4 个 GET，
  由 `lib/features/<feature>/data/http_*_repository.dart` 实现；
- 写操作（记一笔、OCR、偏好开关）走 `HttpRecordRepository` /
  `HttpProfilePreferencesRepository`，成功后 `invalidate` 相关总览 provider；
- `mock_*_repository.dart` 保留给单元测试与 widget 测试做零延迟替身；
- 分层说明见 [architecture.md](architecture.md) 的「接入真实接口」一节。

## 通用约定

| 项 | 约定 |
| --- | --- |
| 金额 | 整数「分」，字段以 `Cents` 结尾（`amountCents`、`totalCents`）；展示层再转元 |
| 百分比 | 0~100 的数值（`double` 或 `int`），不要传 0~1 的小数；展示层只拼 `%` |
| 时间 | ISO-8601 UTC 字符串，如 `2026-12-27T02:25:00Z`；客户端存 `DateTime` 后 `toLocal()` |
| 距离 / 电量 | km、kWh、kWh/100km、bar，均用 `number` |
| 枚举 | 固定英文 code 字符串（见文末「枚举 code」），中文文案由客户端映射 |
| 缺省 | 可空字段允许 `null` 或缺省；数组顺序有语义，客户端按返回顺序展示 |
| 错误 | 非 2xx 统一 `{ "code": "…", "message": "…" }`，`message` 直接展示在 `SectionError` |
| 鉴权 | 待定；401 由客户端统一处理（刷新 token / 跳登录） |

## 接口总览

| # | 方法与路径 | 页面 / 入口 | 对应 Repository（当前为 Mock） | 状态 |
| --- | --- | --- | --- | --- |
| 1 | `GET /api/energy/overview` | 首页「智行能耗」 | `HttpEnergyRepository.fetchOverview()` | 已接入 |
| 2 | `GET /api/bills/overview?month=YYYY-MM` | 账单页 | `HttpBillRepository.fetchOverview()` | 已接入（暂未传 `month`） |
| 3 | `GET /api/stats/overview` | 统计页 | `HttpStatsRepository.fetchOverview()` | 已接入 |
| 4 | `GET /api/profile/overview` | 我的页 | `HttpProfileRepository.fetchOverview()` | 已接入 |
| 5 | `POST /api/records` | 「记一笔」保存 | `HttpRecordRepository.createRecord()` | 已接入 |
| 6 | `POST /api/ocr/receipt` | 记一笔弹层「选图识别」 | `HttpRecordRepository.recognizeReceipt()` | 已接入（见下方说明） |
| 7 | `PATCH /api/profile/preferences` | 我的页三个开关 | `HttpProfilePreferencesRepository.updatePreferences()` | 已接入 |
| 8 | `GET /api/notifications` | 四个页面顶栏未读铃铛 | 无 | 后端已实现，客户端未接入 |
| 9 | `GET /api/vehicles` | 首页「切换车辆」 | 无 | 后端已实现，客户端未接入 |
| 10 | `GET /api/records` | 「全部记录」等入口 | 无 | 后端已实现，客户端未接入 |

## 1. `GET /api/energy/overview`

对应 `lib/features/energy/domain/energy_models.dart` 的 `EnergyOverview`。

### `vehicle`（`VehicleStatus`）

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `name` | string | 车辆昵称，如 `苍蝇一号` |
| `powertrain` | string | 动力类型，`纯电` / `增程`（建议改 code） |
| `online` | bool | 是否在线；状态文案由客户端拼 |
| `rangeKm` | int | 续航，km |
| `batteryPercent` | int | 电量 0~100 |
| `updatedAt` | DateTime | 数据更新时间 |
| `modeLabel` | string | 当前模式，如 `纯电模式` |
| `location` | string | 位置，如 `佛山狮山` |
| `maintenanceDaysLeft` | int | 保养剩余天数 |
| `maintenanceKmLeft` | int | 保养剩余里程，km |
| `unreadNotifications` | int | 未读提醒数（四个页面各一份） |

### `cost`（`CostSummary`）

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `costPerKmCents` | int | 综合每公里成本，分/km（42 → ¥0.42） |
| `monthOverMonthPercent` | double | 相对上月变化，负数表示下降（-8.2） |
| `monthCostCents` | int | 本月总花费，分 |
| `monthKm` | int | 本月里程，km |
| `electricityCostPerKmCents` | int | 纯电每公里成本，分/km |

### `quickMetrics`（`QuickMetrics`）

`todayDistanceKm` double · `todayConsumptionKwhPer100Km` double ·
`averageConsumptionKwhPer100Km` double · `chargesThisMonth` int ·
`tirePressureBar` double · `nextMaintenanceKm` int

### `trendPeriods`（`List<TrendPeriod>`）

**必须凑齐 4 条**，`range` 取值 `sevenDays` / `thirtyDays` / `sixMonths` / `oneYear`；
每条 `{ range, totalCents: int, savedVsPreviousCents: int }`，
`savedVsPreviousCents` 负数表示比上期多花。

### `expenses`（`ExpenseBreakdown`）

`totalCents` int + `items`（6 项，顺序即环形图与图例顺序）：
`{ category: charging | maintenance | parking | toll | carWash | other, amountCents: int }`。

### `recentRecords`（`List<RecentRecord>`）

`{ kind: supercharge | charging | parking, title, occurredLabel, detail, amountCents,
unitPriceLabel? }`。`detail` 是补充数量（`54.2 kWh` / `3 小时`），
`unitPriceLabel` 停车类为 null。

### 示例

```json
{
  "vehicle": {
    "name": "苍蝇一号", "powertrain": "纯电", "online": true,
    "rangeKm": 486, "batteryPercent": 82,
    "updatedAt": "2026-12-27T02:25:00Z",
    "modeLabel": "纯电模式", "location": "佛山狮山",
    "maintenanceDaysLeft": 103, "maintenanceKmLeft": 10910,
    "unreadNotifications": 12
  },
  "cost": {
    "costPerKmCents": 42, "monthOverMonthPercent": -8.2,
    "monthCostCents": 89600, "monthKm": 2140,
    "electricityCostPerKmCents": 12
  },
  "quickMetrics": {
    "todayDistanceKm": 34.6, "todayConsumptionKwhPer100Km": 13.8,
    "averageConsumptionKwhPer100Km": 13.8, "chargesThisMonth": 6,
    "tirePressureBar": 2.4, "nextMaintenanceKm": 1574
  },
  "trendPeriods": [
    {"range": "sevenDays", "totalCents": 21800, "savedVsPreviousCents": 1800},
    {"range": "thirtyDays", "totalCents": 89600, "savedVsPreviousCents": 8400},
    {"range": "sixMonths", "totalCents": 524000, "savedVsPreviousCents": 42000},
    {"range": "oneYear", "totalCents": 1048000, "savedVsPreviousCents": 89000}
  ],
  "expenses": {
    "totalCents": 89600,
    "items": [
      {"category": "charging", "amountCents": 25600},
      {"category": "maintenance", "amountCents": 28000},
      {"category": "parking", "amountCents": 14800},
      {"category": "toll", "amountCents": 11200},
      {"category": "carWash", "amountCents": 7000},
      {"category": "other", "amountCents": 3000}
    ]
  },
  "recentRecords": [
    {"kind": "supercharge", "title": "超充 · 南山科技园超充站",
     "occurredLabel": "今天 17:30", "detail": "54.2 kWh",
     "amountCents": 6840, "unitPriceLabel": "¥1.26/度"},
    {"kind": "charging", "title": "充电 · 特来电科技园站",
     "occurredLabel": "昨天 08:42", "detail": "42.6 kWh",
     "amountCents": 5110, "unitPriceLabel": "¥1.20/度"},
    {"kind": "parking", "title": "停车费 · 万象城 B2",
     "occurredLabel": "昨天 21:15", "detail": "3 小时",
     "amountCents": 2400}
  ]
}
```

## 2. `GET /api/bills/overview?month=YYYY-MM`

对应 `lib/features/bills/domain/bill_models.dart` 的 `BillsOverview`。
`month` 缺省为当前月（按月翻页目前前端只弹提示，接接口时一并补上）。

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `vehicleStatusLabel` | string | 顶栏状态文案，如 `纯电 · 在线` |
| `unreadNotifications` | int | 未读提醒数 |
| `summary.month` | DateTime | 账单月份（取当月 1 号） |
| `summary.totalCents` | int | 当月总支出 |
| `summary.recordCount` | int | 当月账单笔数（展示为 `共 14 笔`） |
| `summary.categories[].label` | string | 分类小计名称（`充电补能` / `维保检测` / `停车/高速`） |
| `summary.categories[].amountCents` | int | 分类小计金额 |
| `groups[].title` | string | 分组标题（`今天 · 6月27日` / `昨天 · 6月26日` / `本月更早记录`） |
| `groups[].records[]` | `BillRecord` | 见下 |

`BillRecord`：`category`（`charge` / `parking` / `maintenance` / `other`）·
`kind`（`supercharge` / `charging` / `parking` / `maintenance` / `toll` / `carWash`）·
`title` · `meta`（副标题：时间、电量或补充说明）· `amountCents` ·
`badge?`（如 `OCR`）· `note?`（金额下方说明，如 `¥1.26/度`、`临停`）。

筛选 chips 及计数、分组小计、日均支出都是客户端算的（`bill_presenter.dart`），
所以接口要返回**当月全量明细**。

```json
{
  "vehicleStatusLabel": "纯电 · 在线",
  "unreadNotifications": 12,
  "summary": {
    "month": "2026-06-01",
    "totalCents": 89600,
    "recordCount": 14,
    "categories": [
      {"label": "充电补能", "amountCents": 25600},
      {"label": "维保检测", "amountCents": 28000},
      {"label": "停车/高速", "amountCents": 36000}
    ]
  },
  "groups": [
    {
      "title": "今天 · 6月27日",
      "records": [
        {"category": "charge", "kind": "supercharge",
         "title": "超充 · 南山科技园超充站",
         "meta": "17:30 · 54.2 kWh · 极氪超充",
         "amountCents": 6840, "badge": "OCR", "note": "¥1.26/度"},
        {"category": "charge", "kind": "charging",
         "title": "家充谷电 · 地下车库慢充",
         "meta": "02:15 · 38.0 kWh · 谷电预约",
         "amountCents": 1216, "note": "¥0.32/度"}
      ]
    }
  ]
}
```

## 3. `GET /api/stats/overview`

对应 `lib/features/stats/domain/stats_models.dart` 的 `StatsOverview`。

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `vehicleStatusLabel` | string | 顶栏状态文案 |
| `unreadNotifications` | int | 未读提醒数 |
| `referenceKwhPer100Km` | double | 官标参考电耗（柱状图虚线），整车固定，不随周期变 |
| `defaultPeriod` | enum `StatsPeriod` | 默认周期，如 `month` |
| `snapshots[]` | `StatsSnapshot` | **4 个周期都给**（`week` / `month` / `halfYear` / `year`），切周期不发请求 |

`StatsSnapshot`：

- `period`：`StatsPeriod`
- `score`（`EfficiencyScore`）：`kwhPer100Km` double · `wltpAchievementPercent` double ·
  `betterThanPercent` int（优于同车型百分比）· `totalKwh` double · `totalKm` int ·
  `regenKwh` double（恒为非负，展示时带 `+`）
- `daily`（7 根柱子）：`{ label: "一"…"日", kwhPer100Km: double }`
- `splits`：`{ kind: commute | highway | climate | sentry, label,
  value: double, unit: per100Km | kwh, percent: int }`（`percent` 为占周期总能耗的整数百分比）
- `charging`（`ChargingStructure`）：`items[]{ kind: homeValley | publicFast | destinationSlow,
  label, kwh: double, priceCentsPerKwh: int }` + `savedCents: int`（错峰节省）

```json
{
  "vehicleStatusLabel": "纯电 · 在线",
  "unreadNotifications": 12,
  "referenceKwhPer100Km": 14.5,
  "defaultPeriod": "month",
  "snapshots": [
    {
      "period": "month",
      "score": {
        "kwhPer100Km": 13.8, "wltpAchievementPercent": 91.4,
        "betterThanPercent": 82, "totalKwh": 295.3,
        "totalKm": 2140, "regenKwh": 42.6
      },
      "daily": [
        {"label": "一", "kwhPer100Km": 13.2},
        {"label": "二", "kwhPer100Km": 12.8},
        {"label": "三", "kwhPer100Km": 15.4},
        {"label": "四", "kwhPer100Km": 12.1},
        {"label": "五", "kwhPer100Km": 13.9},
        {"label": "六", "kwhPer100Km": 15.1},
        {"label": "日", "kwhPer100Km": 14.0}
      ],
      "splits": [
        {"kind": "commute", "label": "城市通勤驱动", "value": 12.4, "unit": "per100Km", "percent": 58},
        {"kind": "highway", "label": "高速巡航驱动", "value": 16.2, "unit": "per100Km", "percent": 29},
        {"kind": "climate", "label": "空调与座舱温控", "value": 26.6, "unit": "kwh", "percent": 9},
        {"kind": "sentry", "label": "哨兵与驻车待机", "value": 11.8, "unit": "kwh", "percent": 4}
      ],
      "charging": {
        "items": [
          {"kind": "homeValley", "label": "家充谷电", "kwh": 148, "priceCentsPerKwh": 32},
          {"kind": "publicFast", "label": "公共超充", "kwh": 105, "priceCentsPerKwh": 126},
          {"kind": "destinationSlow", "label": "目的地慢充", "kwh": 42, "priceCentsPerKwh": 85}
        ],
        "savedCents": 11840
      }
    }
  ]
}
```

> 示例只列了 `month` 一个快照，实际必须返回 4 个，且顺序即周期切换条的展示顺序
> （本周 / 本月 / 近半年 / 全年）。

## 4. `GET /api/profile/overview`

对应 `lib/features/profile/domain/profile_models.dart` 的 `ProfileOverview`。

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `vehicleStatusLabel` | string | 顶栏状态文案 |
| `unreadNotifications` | int | 未读提醒数 |
| `owner.name` | string | 车主称呼 |
| `owner.streakDays` | int | 连续记录天数 |
| `owner.vehicleName` | string | 车型名 |
| `owner.energyType` | string | 能源类型，如 `纯电` |
| `owner.plate` | string | 车牌，如 `粤B·D89216` |
| `owner.totalKm` | int | 累计里程，km |
| `owner.savedCents` | int | 累计省钱，分 |
| `owner.carbonReducedKg` | int | 累计减碳，kg |
| `calibration.batteryKwh` | double | 电池容量，kWh |
| `calibration.officialKwhPer100Km` | double | 官标 WLTP 电耗 |
| `budget.spentCents` | int | 本月已使用，分 |
| `budget.budgetCents` | int | 月度预算，分 |
| `rates[]` | `ElectricityRate` | `{ kind: valley | flat, label, priceCentsPerKwh: int, windowLabel: "23:00 – 07:00" }` |
| `preferences` | `ProfilePreferences` | `{ autoValleyRecognition, highPriceAlert, ocrAutoClassify }` 三个 bool |
| `managementItems[]` | `ManagementItem` | `{ kind: calibration | ocrClassify | backup, title, subtitle }` |
| `appIdentity` | `AppIdentity` | `{ name, version, syncNote, badge }` |

```json
{
  "vehicleStatusLabel": "纯电 · 在线",
  "unreadNotifications": 12,
  "owner": {
    "name": "陈先生", "streakDays": 128, "vehicleName": "智界 S7 Pro",
    "energyType": "纯电", "plate": "粤B·D89216", "totalKm": 25190,
    "savedCents": 482000, "carbonReducedKg": 3140
  },
  "calibration": {"batteryKwh": 82, "officialKwhPer100Km": 14.5},
  "budget": {"spentCents": 89600, "budgetCents": 120000},
  "rates": [
    {"kind": "valley", "label": "家充谷电", "priceCentsPerKwh": 32, "windowLabel": "23:00 – 07:00"},
    {"kind": "flat", "label": "平峰电价", "priceCentsPerKwh": 68, "windowLabel": "07:00 – 23:00"}
  ],
  "preferences": {
    "autoValleyRecognition": true, "highPriceAlert": true, "ocrAutoClassify": true
  },
  "managementItems": [
    {"kind": "calibration", "title": "电池容量与 WLTP 标定", "subtitle": ""},
    {"kind": "ocrClassify", "title": "OCR 票据自动归类",
     "subtitle": "充电截图、停车电子发票自动识别"},
    {"kind": "backup", "title": "能耗与账单明细备份",
     "subtitle": "支持云端同步与年度报表归档"}
  ],
  "appIdentity": {
    "name": "智行能耗 · 纯电专版", "version": "v2.4.0",
    "syncNote": "数据已加密同步", "badge": "最新版"
  }
}
```

## 5. `POST /api/records`（记一笔）

对应 `lib/features/energy/domain/record_energy_models.dart` 的 `RecordEnergyDraft`。

| 字段 | 类型 | 必填 | 说明 |
| --- | --- | --- | --- |
| `type` | enum | 是 | `charge` / `parking` / `maintenance` / `toll` |
| `station` | string | 否 | 站点 / 商户名称 |
| `kwh` | double | charge 时是 | 充电量；非充电类型传 0 |
| `costCents` | int | 是 | 实付金额，必须 > 0 |

校验规则与 `validateRecordInput` 一致：金额必须 > 0，`charge` 还要求 `kwh > 0`。

> 弹层里还有「单价（元/度）」「当前总里程（km）」两个输入框，目前**没有进入
> `RecordEnergyDraft`**；要落库需补 `unitPriceCentsPerKwh` / `odometerKm`
> （以及可选的 `occurredAt`，缺省为服务端当前时间）。

```json
{"type": "charge", "station": "南山科技园超充站", "kwh": 54.2, "costCents": 6840}
```

成功返回 201 + 新建记录（`{ "id": "…" }`）。保存成功后客户端需要
`invalidate` 四个 overview provider（`energyOverviewProvider` / `billsOverviewProvider` /
`statsOverviewProvider` / `profileOverviewProvider`）。

## 6. `POST /api/ocr/receipt`

入参：`multipart/form-data`，字段 `file`（票据 / 截图）。出参对应 `OcrReceiptSample`：

| 字段 | 类型 | 说明 |
| --- | --- | --- |
| `title` | string | 识别结果标题，如 `已识别 · 极氪超充订单截图` |
| `summary` | string | 识别结果摘要 |
| `station` | string | 提取的站点 / 商户 |
| `kwhText` | string | 充电量文本，如 `54.2` |
| `costText` | string | 金额文本，如 `68.40` |
| `unitPriceText` | string | 单价文本，如 `1.26` |
| `confidencePercent` | int | 置信度 0~100 |

```json
{
  "title": "已识别 · 极氪超充订单截图",
  "summary": "南山科技园超充站 · 54.2 kWh · ¥68.40",
  "station": "南山科技园超充站",
  "kwhText": "54.2", "costText": "68.40", "unitPriceText": "1.26",
  "confidencePercent": 98
}
```

> 建议改发数值型 `station` / `kwh` / `costCents` / `unitPriceCents` / `confidence`，
> 现在 `summary`、`kwhText` 都是拼好的中文与字符串。

## 7. `PATCH /api/profile/preferences`

入参为三个开关的任意子集，返回最新 `preferences`：

```json
{"highPriceAlert": false}
```

注意「OCR 票据自动归类」在管理列表项点击时也会切同一个开关（`profile_page.dart`），
两处都要走这个接口。

## 8. 待确认的接口

下面几个入口 UI 上已经有了，但当前只弹 SnackBar / 提示，要做需要新接口：

| 入口 | 需要的接口 |
| --- | --- |
| 四个页面顶栏的未读铃铛 | `GET /api/notifications`（列表 / 已读），现在只有未读数 |
| 首页「切换车辆」 | `GET /api/vehicles`，现在提示「当前仅有一辆车辆」 |
| 首页「全部记录」 | `GET /api/records?page=&size=&month=&category=`，分页 |
| 首页「行程回顾」「续航达成率」 | 尚无数据模型，需先定字段 |
| 账单月份左右翻页 | 复用 `GET /api/bills/overview?month=` |
| 我的页「车辆档案编辑」「电池容量与 WLTP 标定」「数据备份」 | 分别需要 PATCH 档案、PATCH 标定、备份触发 / 查询接口 |

## 客户端派生字段（接口不用返回）

| 页面 | 客户端自己算的东西 |
| --- | --- |
| 首页 | 开销各项占比（最大余数法）、`VehicleStatus.statusLabel`（= `powertrain · 在线/离线`）、趋势对比文案 |
| 账单 | 筛选 chips 及计数、分组小计「支出 ¥…」、日均支出、月度标题 |
| 统计 | 谷电占比、柱高归一化与最低电耗高亮、最低电耗徽标、按 `period` 选快照 |
| 我的 | 预算使用率与进度条、金额 / 里程 / 电价格式化 |

## 9. 小组件数据源（附加接口）

车况的真实来源从「deepal-lsp 模块 / 服务端 VDP 轮询」换成了
**App 内自己用系统 `AppWidgetHost` 绑定并读深蓝官方小组件**（思路同 pocket-car-control 的 brand pack）。
服务端下发「适配包」：一份 JSON 说明去哪个官方 App 的哪个小组件、按哪些 View id 读哪些字段。
官方 App 改版时只要服务端更新适配包，客户端不用发版。

绑定细节（`android/app/src/main/kotlin/com/deepal/log/WidgetHostBridge.kt`）：

- 不需要在桌面添加小组件。普通 App 没有 `BIND_APPWIDGET`，首次 `bindAppWidgetIdIfAllowed` 返回 false 时
  用 `ACTION_APPWIDGET_BIND` 拉起系统授权页，用户点「允许」后系统按包记住授权，之后绑定不再弹窗。
- manifest 要声明 `android.permission.BIND_APPWIDGET`（`tools:ignore="ProtectedPermissions"`）和
  `<queries><package android:name="deepal.com.cn.app"/></queries>`（Android 11+ 包可见性，否则枚举不到小组件）。
- `host.createView(...)` 之后必须再 `host.startListening()`，系统才会把当前 RemoteViews 投递到宿主 View 上；
  只调 `createView` 的话快照永远是空的。

| 接口 | 说明 |
| --- | --- |
| `GET /api/widget-packs` | 可下载的适配包摘要：`{ "packs": [{ id, name, version, packageName }] }` |
| `GET /api/widget-packs/deepal` | 适配包本体（见下） |
| `POST /api/vehicle/widget-reading` | 上报一条读数（写 `vehicle_widget_readings` + 投影到 `vehicles`） |
| `GET /api/vehicle/widget-reading` | 最近一条读数（没有则 404） |

适配包字段：

- `schema`（客户端只认 1）/ `id` / `name` / `version` / `packageName`
- `providers[]`：`role`（`vehicle` 车况主卡 / `dailyReport` 昨日行车）、`provider`（小组件类名）、
  `fields`（语义字段名 → View id）、`guards`（`blockIfVisible` 出现即未登录 / 无权限；
  `loadingIfVisible` 出现即刷新中）、`refresh`（刷新时可点击的 View id，按顺序取第一个可见的）

上报请求体：
`{ "batteryPercent": 76, "rangeKm": 343, "statusText": "站岗中", "yesterdayKm": 5.6, "yesterdayKwhPer100Km": 14.8, "capturedAt": "2026-12-29T14:16:00Z" }`
（`yesterday*` 可空；`capturedAt` 由小组件的 `HH:mm` 补成完整时间）

小组件能提供的字段只有：电量、续航、更新时间（`tvWidgetTime`）、状态文案（`tvMainInfo`）与昨日三项
（里程 / 电耗 / 油耗）。胎压、保养、总里程、位置在小组件里没有。

## 待确认 / 风险

1. **中文文案当数据下发**：`occurredLabel`（`今天 17:30`）、`groups[].title`
   （`今天 · 6月27日`）、`BillRecord.meta`、`summary.categories[].label`、
   `EnergySplitItem.label`、`ChargingMethodItem.label`、`managementItems.title/subtitle`、
   `appIdentity.*` 都是拼好的文案。跨天后「今天」会停在昨天。
   `lib/core/format/formatters.dart` 已有 `formatOccurredAtLabel` / `formatDayTitle` /
   `formatMonthLabel`，建议接口改发 `DateTime` + 枚举，文案客户端拼。
2. **重复字段**：四个 overview 各带一份 `unreadNotifications`，其中三个还各带
   `vehicleStatusLabel` 字符串，而首页是用 `powertrain + online` 自己拼的
   （`VehicleStatus.statusLabel`）。建议抽公共 `/api/vehicle/status` 统一。
3. **枚举不一致**：`RecentRecord.kind` 只有 3 个值（supercharge / charging / parking），
   而 `BillRecord.kind` 是 6 个；建议统一成一套。
4. **数据自洽**：`summary.totalCents` 应等于 `categories` 之和，`expenses.totalCents`
   应等于 `items` 之和。Mock 里 `recordCount = 14` 但只给了 7 条明细，
   需明确是全量还是分页首屏。
5. **统计一次返回 4 个周期**：现在切周期不发请求；数据量大时可改成
   `GET /api/stats/overview?period=`，但要同步改 `StatsOverview.snapshots`。

## 枚举 code

| 枚举 | 取值 | 中文 / 备注 |
| --- | --- | --- |
| `TrendRange` | `sevenDays` / `thirtyDays` / `sixMonths` / `oneYear` | 7天 / 30天 / 半年 / 1年 |
| `ExpenseCategory` | `charging` / `maintenance` / `parking` / `toll` / `carWash` / `other` | 充电 / 保养 / 停车 / 过路费 / 洗车 / 其他（顺序即环形图顺序） |
| `EnergyRecordKind` | `supercharge` / `charging` / `parking` | 最近记录的图标语义 |
| `BillCategory` | `charge` / `parking` / `maintenance` / `other` | 充电 / 停车 / 保养 / 高速·洗车（筛选 chips 顺序） |
| `BillKind` | `supercharge` / `charging` / `parking` / `maintenance` / `toll` / `carWash` | 列表行图标与配色语义 |
| `StatsPeriod` | `week` / `month` / `halfYear` / `year` | 本周 / 本月 / 近半年 / 全年 |
| `EnergySplitKind` | `commute` / `highway` / `climate` / `sentry` | 城市通勤驱动 / 高速巡航驱动 / 空调与座舱温控 / 哨兵与驻车待机 |
| `EnergySplitUnit` | `per100Km` / `kwh` | 单位后缀 `kWh/100km` / `kWh` |
| `ChargingMethodKind` | `homeValley` / `publicFast` / `destinationSlow` | 家充谷电 / 公共超充 / 目的地慢充 |
| `ElectricityRateKind` | `valley` / `flat` | 谷电档（高亮）/ 平峰档 |
| `ManagementItemKind` | `calibration` / `ocrClassify` / `backup` | 电池容量与 WLTP 标定 / OCR 票据自动归类 / 能耗与账单明细备份 |
| `RecordType` | `charge` / `parking` / `maintenance` / `toll` | 充电补能 / 停车费 / 保养 / 高速 |

## 客户端接入现状

1. `pubspec.yaml` 引入 `http`；统一封装在 `lib/core/network/`：
   `ApiClient`（JSON / multipart、15s 超时、`ApiException` 映射）、
   `json_decode.dart`（字段类型校验）、`api_providers.dart`（全局 `apiClientProvider`）；
2. `AppConfig.apiBaseUrl` = `String.fromEnvironment('API_BASE_URL')`，默认
   `http://114.132.222.155:18080`；
3. 四个 feature 各新增 `http_xxx_repository.dart` 实现原 Repository 接口，
   `domain/providers.dart` 已换成 HTTP 实现；
4. `POST /api/records` 由 AppShell 的「记一笔」调用，成功后 `invalidate`
   `energyOverviewProvider` / `billsOverviewProvider` / `statsOverviewProvider` /
   `profileOverviewProvider`；失败展示服务端 `message`；
5. `PATCH /api/profile/preferences` 由「我的」页三个开关调用（只发改动的那一项，
   乐观更新 + 失败回滚）；
6. `POST /api/ocr/receipt`：客户端还没接系统选图器，`lib/features/energy/data/ocr_demo_receipts.dart`
   内置三张内容不同的 1×1 PNG 模拟选图，服务端 DemoRecognizer 会稳定命中三张示例票据；
   接入真实 OCR / 选图器后删掉该文件即可；
7. Android `AndroidManifest.xml` 已开 `INTERNET` 权限与 `usesCleartextTraffic`；
   iOS `Info.plist` 加了 `NSAppTransportSecurity` 的 `NSAllowsArbitraryLoads`（明文 HTTP 用，
   改 HTTPS 后应删掉）；
8. 网络日志 adapter（ispectify）暂未接入，需要时按 [DEBUG.md](DEBUG.md) 添加。
9. 小组件数据源：`lib/features/widget_reading/`（`WidgetPack` / `WidgetSnapshot` 解析、`WidgetIntake` 编排、
   `WidgetHost` 方法通道桥）+ `android/app/src/main/kotlin/com/deepal/log/WidgetHostBridge.kt`（AppWidgetHost）。
   入口在「我的」页「车况数据源」：下载适配包（本地缓存）→ 绑定小组件 → 读取并上报 → `invalidate` 首页总览。
   首页下拉刷新会通过 `WidgetReadingRefresher` 同步一次：仅在 Android、已下载适配包且所需小组件均已绑定时，
   才点击小组件刷新并上报；随后重新拉取总览。未配置时静默跳过，读取失败也不阻塞首页刷新。
