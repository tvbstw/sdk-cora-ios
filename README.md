# CORA iOS SDK

CORA iOS SDK 提供訪客識別（`cora_id`）、自動與手動事件追蹤、App 內行銷活動、實驗旗標。最低支援 iOS 13.0，同一份套件也支援 tvOS 15.0 以上（Apple TV，見 [§6.4](#64-apple-tvtvos)）。

**適用對象**：要把 CORA SDK 接進自家 iOS App 的工程師。

### 最小範例

```swift
import CORAIdentitySDK

CORA.shared.configure(config: CORAConfig(
    writeKey: "{write_key}",
    apiEndpoint: "{api_endpoint}"
))

CORA.shared.onReady { visitor in
    print("cora_id:", visitor.coraId)
}
```

App 的 bundle id 必須先在後台「品牌設定 → App」註冊，否則後端回 403。

---

## 目錄

1. [安裝](#1-安裝)
2. [configure 初始化](#2-configure-初始化)
3. [身分 API](#3-身分-api)
4. [畫面追蹤](#4-畫面追蹤)
5. [裝置識別碼](#5-裝置識別碼)
6. [行銷活動](#6-行銷活動)
7. [WebView](#7-webview)
8. [實驗旗標](#8-實驗旗標)
9. [與 mParticle 並行](#9-與-mparticle-並行)
10. [已知限制](#10-已知限制)
11. [版本與更新](#11-版本與更新)

---

## 1. 安裝

| 項目 | 需求 |
|---|---|
| 最低系統 | iOS 13.0（Package.swift `.iOS(.v13)`、podspec `deployment_target 13.0`）；iOS 13 沒有 ATT（iOS 14 起才有），不送 `att_status` 與 IDFA |
| tvOS | 15.0 以上（Package.swift `.tvOS(.v15)`、podspec `tvos.deployment_target 15.0`），同一個 product / pod，不需另外安裝 |
| 開發工具 | Xcode 16 以上（`swift-tools-version:6.0`） |
| 安裝方式 | Swift Package Manager 或 CocoaPods |

Expo / React Native App 請改用 `@tvbstw/cora-expo-sdk`，最低系統以該套件的需求為準（Expo SDK 58 為 iOS 16.4）。

| SPM product | 用途 |
|---|---|
| `CORAIdentitySDK` | 核心：識別、追蹤、旗標、WebView 身分延續 |
| `CORACampaigns` | 行銷活動顯示（相依 `CORAIdentitySDK`） |

以 Swift Package Manager 引用本 repo（Xcode：File > Add Package Dependencies，貼上 repo 網址）：

```swift
// Package.swift
.package(url: "https://github.com/tvbstw/sdk-cora-ios.git", from: "1.3.0"),
// target 依需要加入：
.product(name: "CORAIdentitySDK", package: "sdk-cora-ios"),
.product(name: "CORACampaigns", package: "sdk-cora-ios"),
```

以 CocoaPods 引用（含 `use_frameworks!` 的專案，例如 Expo / React Native）：

```ruby
# Podfile
pod 'CORAIdentitySDK', :podspec => 'https://raw.githubusercontent.com/tvbstw/sdk-cora-ios/1.3.0/CORAIdentitySDK.podspec'
pod 'CORACampaigns',   :podspec => 'https://raw.githubusercontent.com/tvbstw/sdk-cora-ios/1.3.0/CORACampaigns.podspec'  # 需要行銷活動時
```

SDK 以預編譯的 XCFramework 發佈（放在各版本 Release 的附件），SPM 與 CocoaPods 都下載同一份檔案，App 端不需要編譯 SDK。兩個 XCFramework 皆為 dynamic framework，Xcode 會自動嵌入 App。

**隱私清單**：SDK 的每個模組都附有 `PrivacyInfo.xcprivacy`（SPM 與 CocoaPods 皆會自動併入 App），只宣告 Apple 要求的 UserDefaults 存取理由（`CA92.1`），不宣告資料類型與追蹤。App Store Connect 的隱私標籤由 App 自行填寫。

- 本 repo 公開，安裝不需要 GitHub 帳號或 token。
- 請釘在正式版本（SPM 用 `from:`、CocoaPods 用網址中的版本號），不要追 `main`；升版方式見 [11. 版本與更新](#11-版本與更新)。

---

## 2. configure 初始化

在 App 啟動時呼叫一次。

```swift
import CORAIdentitySDK

CORA.shared.configure(config: CORAConfig(
    writeKey: "{write_key}",
    brand: "{brand}",               // 選填
    apiEndpoint: "{api_endpoint}"
))
```

### CORAConfig

| 參數 | 必填 | 型別 | 預設值 | 說明 |
|---|---|---|---|---|
| `writeKey` | 必填 | `String` | — | 品牌寫入金鑰 |
| `brand` | 選填 | `String?` | `nil` | 品牌代碼；`nil` 時由 write key 自動判定 |
| `apiEndpoint` | 必填 | `String` | — | CORA 後端 API base URL |
| `appId` | 選填 | `String?` | `Bundle.main.bundleIdentifier` | App 識別；後台註冊的就是這個值 |
| `webViewAllowlist` | 選填 | `[String]?` | `nil` | 覆寫 WebView 身分延續適用的網域（見 [§7](#7-webview)）；`nil` 時使用 CORA 伺服器提供的網域清單（取得失敗時沿用上次快取；沒有清單時不帶入身分，SDK 不內建任何網域）；傳入空陣列即不對任何網域帶入身分 |
| `keychainAccessGroup` | 選填 | `String?` | `nil` | 與同 Team 其他 App 共用 `cora_id`（見 [§5.3](#53-keychain-access-group-共用-cora_id)） |

### App 必須先註冊

App 的 bundle id（或您覆寫的 `appId`）必須先在後台「**品牌設定 → App**」註冊。**未註冊的 App，後端會回 403**，裝置資料不會進 CORA。

### 關閉自動 page_view

預設會自動送 `page_view`（見 [§4](#4-畫面追蹤)）。要關閉，在 `configure(config:)` 之前呼叫：

```swift
CORA.shared.configure(defaultTracking: DefaultTracking(pageViews: false))
```

### 送出自訂事件（track）

`configure` 之後，任何時候都能呼叫：

```swift
CORA.shared.track(eventType: "video_play", properties: [
    "video_id": "vid-001",
    "duration_sec": 180,
])

CORA.shared.track(eventType: "button_click")  // properties 可省略
```

| 參數 | 必填 | 說明 |
|---|---|---|
| `eventType` | 是 | 事件名稱，snake_case，不可為空字串（空字串會被丟棄，DEBUG build 會印警告） |
| `properties` | 否 | 事件參數，key 用 snake_case，值須可轉成 JSON（字串、數字、布林、陣列、巢狀字典） |

- 沒有回傳值、不會 throw（fire-and-forget）；事件先進本機佇列再批次送出，離線時會保留，連線後補送。
- `cora_id`、`event_id`、`session_id`、`platform`、`brand`、`timestamp` 由 SDK 自動填入，您帶的同名欄位會被忽略。
- `configure` 完成前呼叫會先暫存，完成後補送；`setOptOut(true)`、品牌停用、SDK 版本被封鎖時為 no-op。
- 想立刻送出可呼叫 `CORA.shared.flush()`。
- 事件名稱 SDK 不檢查，由後端軟驗證；請與後台事件字典一致。

### 其他

- `CORA.shared.flush()`：立刻送出尚未送出的事件（離線時累積的佇列）。
- `CORA.shared.reset()`：清空本機所有狀態，主要給測試使用。

---

## 3. 身分 API

SDK 在 Keychain 為每台裝置維護一個 `cora_id`。

### 3.1 取得 cora_id

```swift
let unsubscribe = CORA.shared.onReady { visitor in
    print(visitor.coraId, visitor.isNew)
}
// 不需要時呼叫 unsubscribe()

let id: String? = CORA.shared.getCoraId()   // 同步；尚未初始化時為 nil
```

`onReady` 在取得永久 `cora_id` 後觸發；呼叫時若已取得，callback 會立刻執行。尚未取得前（例如首次啟動且離線），不會觸發 callback；此時 `getCoraId()` 可能回傳 `cora_temp_` 開頭的暫時 ID，請勿把它當成正式識別存起來。

### 3.2 collect（送出識別資料）

```swift
CORA.shared.collect(email: "user@example.com", memberId: "{member_id}") { result in
    switch result {
    case .success(let coraId, let profileSwitched): break
    case .queued: break            // 離線或尚未初始化，稍後自動送出
    case .failure(let error): break
    }
}
```

可傳 `email`、`phone`、`memberId`、`lineId`。`profileSwitched == true` 表示該身分已屬於另一個 profile，`cora_id` 已切換為該 profile 的 ID。

### 3.3 anonymize（登出）

```swift
CORA.shared.anonymize { result in /* 同 collect 的 CORAResult */ }
CORA.shared.anonymize(forgetDevice: true) { result in /* 同上 */ }
```

登出後 `cora_id` 會更換。已開著的 WebView 頁面請重新載入，才會套用新身分（見 [§7](#7-webview)）。

為了維持跨工作階段的辨識率，登出後仍可能依裝置層級的特徵，把之後的活動（例如重新開啟 App，或在同一台裝置登入其他帳號）連回登出前的 profile。

需要讓登出後的使用者成為完全獨立的新 profile 時，傳入 `forgetDevice` 為 `true`。適用於多人共用的裝置，或 App 支援在同一台裝置切換帳號的情境：

- 這台裝置之後不會再依裝置特徵連回先前的 profile。
- 原使用者再次登入時，仍會依帳號回到原本的 profile。

### 3.4 使用者屬性

```swift
CORA.shared.setUserAttributes(["plan": "pro", "old_key": nil])  // nil 代表移除
CORA.shared.setUserAttribute("plan", "pro")
CORA.shared.appendUserAttribute("interests", "sports")           // 附加到陣列型屬性
```

> **注意**：尚未取得永久 `cora_id`、離線、或使用者已 opt-out 時，屬性寫入會被靜默丟棄，請在 `onReady` 之後呼叫。屬性 key 需已在後台屬性字典定義，未知 key 或型別錯誤會被後端拒絕。

### 3.5 optIn（管道同意）

```swift
CORA.shared.optIn(channel: "sms", optIn: true) { ok in /* 後端接受才為 true */ }
```

| 參數 | 說明 |
|---|---|
| `channel` | `line` / `email` / `sms`。`push` 直接回 `false`、不送出請求：App Push 只看系統通知權限，沒有推播同意 |
| `optIn` | 預設 `true` |
| `source` | 預設 `sdk`；明確訂閱用 `inline:<brand>:<campaign_id>` 或 `survey:<brand>:<campaign_id>` |
| `consentText` | 當時顯示給訪客的同意文字；`inline:*` / `survey:*` 必填 |

> **Email 的語意**：`channel` 為 `email` 且 `optIn: false` 時，等同「退訂這個品牌的所有 Email」（品牌由 write key／App 註冊對應，對不到品牌則退訂所有品牌）；不再寫入 Email 同意紀錄，`optIn: true` 也不會讓人進入寄送名單，訂閱電子報請走名單訂閱。`line` / `sms` 維持原本的同意語意。

### 3.6 setOptOut（全面停止蒐集）

```swift
CORA.shared.setOptOut(true)   // 持久化；停止所有網路請求並丟棄佇列
CORA.shared.setOptOut(false)  // 恢復
```

這是本機總開關，與 `optIn`（管道同意，會送到後端）是兩件事。

---

## 4. 畫面追蹤

### 4.1 自動 page_view

預設 SDK 會在每個 UIKit 畫面出現（`viewDidAppear`）時送一筆 `page_view`：

- 畫面名稱由 ViewController 類別名推導：去掉字尾 `ViewController` / `Controller` / `VC` 後轉 snake_case（`ArticleDetailViewController` → `article_detail`）。
- 系統與容器 VC（如 `UINavigationController`、`UITabBarController`）不會送。
- 在畫面出現後立即呼叫 `setScreen`，會取代自動那筆，只送您報的畫面。

### 4.2 setScreen（手動 / 覆寫）

```swift
CORA.shared.setScreen("ArticleDetail", path: "12345", params: ["from": "push"], category: "news")

CORA.shared.setScreen("ArticleDetail", path: "12345", properties: [
    "content_title": "標題", "content_id": "12345", "content_tags": ["a", "b"],
])
```

| 參數 | 說明 |
|---|---|
| `name` | 畫面名稱，會正規化為 snake_case |
| `path` | 選填子路徑（例如文章 ID） |
| `params` | 選填 query 參數 |
| `category` | 選填內容分類 |
| `properties` | 選填自訂屬性（自由 key），併入該次 `page_view`；值型別同 `track`，可用 `NSNull()` 表示空值 |

`properties` 規則：`url`、`path`、`screen`、`page_location`、`page_path`、`page_referrer` 由 SDK 填寫，傳入同名 key 會被丟棄；`page_title` 傳入非空字串時取代預設標題；同時給 `category` 參數與 `properties["category"]` 時以參數為準；空字串 key 會被忽略。2 秒內同一畫面的重複呼叫仍只送第一筆。

**SwiftUI 畫面必須手動呼叫 `setScreen`**（例如 `.onAppear`），自動 page_view 只涵蓋 UIKit。

### 4.3 後台活動的頁面網址條件

後台建立行銷活動時，「頁面網址」條件以 `https://ios.app/{screen}[/{path}]` 比對 App 畫面。例：`setScreen("ArticleDetail", path: "12345")` 對應 `https://ios.app/article_detail/12345`。

後台條件沿用既有「比對方式 + 值」：

| 想比對 | 比對方式 | 值 |
|---|---|---|
| 單一畫面 | 等於 | `https://ios.app/article_detail` |
| 畫面底下所有文章 | 開頭是 | `https://ios.app/article_detail/` |
| 所有 iOS 畫面 | 開頭是 | `https://ios.app/` |

同一個活動要涵蓋 Android，需另加 `https://android.app/` 的條件。

---

## 5. 裝置識別碼

取得永久 `cora_id` 後，SDK 會把裝置識別碼綁到訪客，並回報 App 版本、OS 版本與機型。前提是 App 已註冊（[§2](#app-必須先註冊)）。

### 5.1 idfv（自動）

`identifierForVendor` 會自動送出，不需設定。

### 5.2 IDFA 與 ATT

IDFA **只在 ATT 狀態為 `.authorized` 時才會讀取與送出**。SDK 不會自己跳出 ATT 詢問，由 App 處理：

1. `Info.plist` 加上 `NSUserTrackingUsageDescription`。
2. App 自行呼叫 `ATTrackingManager.requestTrackingAuthorization`。
3. 授權結果出來後呼叫 `CORA.shared.refreshDeviceIdentity()`，SDK 會重新讀取 IDFA 並回報。

### 5.3 Keychain Access Group 共用 cora_id

同一個 Apple Team 的多個 App 要共用同一個 `cora_id`：

1. 每個 App 開啟 **Keychain Sharing** capability，加入同一個 group。
2. 每個 App 的 `CORAConfig` 傳入相同的 `keychainAccessGroup`：

```swift
CORAConfig(writeKey: "{write_key}", apiEndpoint: "{api_endpoint}",
           keychainAccessGroup: "{TeamID}.com.{company}.shared")
```

已安裝舊版（未共用）的 App，原有的 `cora_id` 會沿用並加入共用。沒有設定 Keychain Sharing entitlement 時，SDK 不會報錯，但各 App 仍各自持有獨立的 `cora_id`。

### 5.4 推播 token 與通知權限

從 1.2.0 起 SDK **自動收集**推播 token，App 不需改現有推播寫法（原生 APNs、Firebase、OneSignal、Braze 皆可）。SDK 不在編譯期依賴 Firebase 或任何推播 SDK。

| 來源 | 取得 | 關閉方式 |
|---|---|---|
| 加掛 App Delegate 的 `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)`（一定先呼叫 App 與其他 SDK 原本的實作） | APNs device token | Info.plist `CORAAppDelegateProxyEnabled` = `NO` |
| App 有 Firebase iOS SDK 時，執行期讀取 `Messaging` 的 APNs token、FCM token 與 Firebase Installation ID | APNs / FCM / FID | — |
| 權限已授權但這次啟動 App 沒註冊遠端通知時，補呼叫一次 `registerForRemoteNotifications()`（不跳權限詢問） | APNs（經第一列） | Info.plist `CORAAutoRegisterForRemoteNotifications` = `NO` |

- SDK **不會**詢問通知權限；詢問時機由 App 決定。
- APNs 環境依 `embedded.mobileprovision` 的 `aps-environment` 判斷：`development` 為 `sandbox`，其他或沒有該檔（App Store / TestFlight）為 `production`；模擬器一律 `sandbox`。

關閉 App Delegate 加掛時，請自行轉交 APNs token。App Delegate 靠訊息轉發回應（如 SwiftUI `@UIApplicationDelegateAdaptor`）時 SDK 不會加掛，沒有 Firebase 的 App 也請照這樣轉交：

```swift
func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    CORA.shared.setAPNsToken(deviceToken)
}
```

也可以手動傳入任何一種 token（自動收集失敗、或 App 想自己控制時）：

```swift
CORA.shared.setPushToken(fcmToken, provider: .fcm)      // .apns / .fcm / .fcmFID / .expo
CORA.shared.setPushToken(fcmToken)                      // 1.1.0 既有寫法，等同 provider: .fcm
CORA.shared.setPushToken("", provider: .apns)           // 清除該種 token
```

- 每種 token 各自存在 Keychain（僅限本機），隨 `POST /api/v1/sdk/install` 的 `push_tokens` 上報。沒有任何 token 時不帶這個欄位，舊行為不變。
- 手動傳入與自動收集的同種 token 以最後寫入為準。
- 傳 `""` 表示「這台裝置不要收 CORA 推播」：後端清除該種 token，之後自動收集與 `setAPNsToken` 都不會把同一個 token 填回，直到出現新的 token。這個狀態綁在裝置上，`anonymize` / `reset` 後仍保留，所以**登出時不要傳 `""`**，否則下一位使用者也收不到。App 內的「接收行銷推播」開關是這台裝置的設定，關閉時正好用 `""` 清除（見下方 App Store 4.5.4）。
- token 不會寫進 log。
- SDK 在啟動與回到前景時讀取系統通知權限（`granted` / `denied` / `not_determined` / `provisional`），token 或權限有變就重報一次 install。
- 系統通知權限就是推播開關：權限為 `granted` 且有有效 token 的裝置就收得到 CORA 推播，SDK 不另外寫推播同意。

#### 前景顯示、delegate 時機與同意（SPEC-011 §4.14）

- **前景顯示**：App 在前景時 iOS 預設不顯示通知。實作 `userNotificationCenter(_:willPresent:withCompletionHandler:)` 並回傳 `[.banner, .list]`，否則前景收不到畫面。
- **delegate 設定時機**：`UNUserNotificationCenter.current().delegate` 必須在 App 啟動完成前（`application(_:willFinishLaunchingWithOptions:)` 或 `didFinishLaunchingWithOptions`）設定；太晚設定時，冷啟動當下的點擊可能漏掉，`notification_click` 就不會送出。
- **App Store 4.5.4**：行銷推播必須在 App 畫面上以同意文字明確取得同意，且 App 內要能退訂。CORA 只看系統通知權限與 token，**不會**檢查 App 是否顯示過同意文字——這是上線前提，由品牌 App 負責：顯示同意文字、提供 App 內「接收行銷推播」開關。使用者關掉時把每一種 token 都清掉；再打開時，對關掉時清掉的每一種 token 用 `setPushToken(_:provider:)` 手動傳回目前的值。`setAPNsToken` 與自動收集都算自動來源，**不會**解除 `""` 的清除，所以 APNs 也要走手動：

  ```swift
  // 關閉
  for provider in CORAPushProvider.allCases { CORA.shared.setPushToken("", provider: provider) }
  // 重新開啟（App 有用到的每一種）
  CORA.shared.setPushToken(deviceToken.map { String(format: "%02x", $0) }.joined(), provider: .apns)
  CORA.shared.setPushToken(fcmToken, provider: .fcm)
  ```

  `optIn(channel: "push", …)` 已不再接受。1.3.0 與更早的版本會在權限 granted 時寫入推播同意；後端改為只看通知權限後不再讀取它，所以這版 SDK 要在後端更新之後才發佈。

### 5.5 推播點擊

```swift
CORA.shared.setNotificationClickHandler { clickType, clickTarget in
    // 由 App 決定怎麼開頁
}

func userNotificationCenter(_ center: UNUserNotificationCenter,
                            didReceive response: UNNotificationResponse,
                            withCompletionHandler completionHandler: @escaping () -> Void) {
    CORA.shared.handleNotificationResponse(response)
    completionHandler()
}
```

- 只處理 `userInfo` 帶 `cora.message_id` 的通知；其他通知完全忽略。
- 每次點擊送一筆 `notification_click`（`campaign_id` = `cora.task_id`、`message_id`、`click_url` = `cora.click_target`）。
- 有註冊 handler 時在主執行緒呼叫 `(clickType, clickTarget)`；沒註冊時只送事件，SDK 不會自行開頁。

---

## 6. 行銷活動

行銷活動由 `CORACampaigns` product 提供，需在 `configure` 之後啟動：

```swift
import CORACampaigns

CORACampaignCenter.shared.start()
```

啟動後，SDK 會依目前畫面查詢符合的活動並以獨立 window 顯示；曝光、點擊、關閉與頻率上限皆由 SDK 處理。

### 6.1 支援的樣板

| 樣板 | 說明 |
|---|---|
| `popup-default` | 文字彈窗 |
| `popup-image` | 圖片彈窗 |
| `floating-lightbox` | 浮動單圖 |
| `floating-carousel` | 浮動輪播 |
| `email_capture` | 收集 Email；送出後會先記錄 Email 再登記訂閱，兩步都成功才算成功。活動串接興趣訂閱名單時，第二步改為寫入讀者勾選的名單（2 份以上才顯示勾選、只有 1 份直接訂閱），不登記品牌電子報同意 |

嵌入式（inline）樣板尚未提供，見 [§10](#10-已知限制)。

### 6.2 API

```swift
// 捲動深度觸發的活動：由 App 回報目前畫面捲動比例 0...1
CORACampaignCenter.shared.reportScroll(0.45)

// 阻擋 suppress key 相符的活動；"*" 阻擋全部
CORACampaignCenter.shared.suppressCampaigns(["checkout"])

// 活動預覽連結：回傳 true 代表已被取用
let handled = CORACampaignCenter.shared.handlePreviewURL(url)
CORACampaignCenter.shared.exitPreview()
```

SDK 不會自己監聽 ScrollView，**沒有呼叫 `reportScroll`，以「捲動深度」為顯示時機的活動不會顯示**。

### 6.3 連結開啟方式

| `link_target` | 行為 |
|---|---|
| `_blank`（預設） | 以 `SFSafariViewController` 開啟；若為 CORA 管理的品牌網域，會自動帶入訪客身分 |
| `_self` | 交給 App：設定 `CORACampaignCenter.shared.onCampaignLink = { url in ... }`，由您的路由處理 |

tvOS 的連結行為不同，見 [§6.4](#64-apple-tvtvos)。

### 6.4 Apple TV（tvOS）

活動在 Apple TV 上只靠遙控器（Siri Remote、舊款遙控器、遊戲手把）操作，App 不需要額外設定（SPEC-010 §4.4.6）：

| 遙控器 | 行為 |
|---|---|
| 活動出現 | 立即取得焦點，焦點不會移回 App，直到活動關閉。初始焦點依序為：按鈕 → 整張可點的圖片 / 輪播目前這張 → Email 輸入框 → 關閉鈕 |
| 滑動 / 方向鍵 | 在活動內移動焦點。焦點在輪播圖片上時，左右切換上一張 / 下一張（到頭循環）；圓點也可取得焦點 |
| 按下觸控板（select） | 等同點擊目前焦點，事件與手機相同 |
| Menu / 返回鍵 | 等同按關閉鈕（發 `campaign_dismissed`、套用同一套頻率限制）；系統鍵盤開著時先收鍵盤，不關閉活動 |
| 活動關閉後 | 焦點回到活動出現前 App 的焦點元件；該元件已不在畫面上時由系統決定 |

- 取得焦點的元件會放大並加陰影；關閉鈕另加外框，尺寸小也看得出來。
- 焦點停在輪播上時暫停自動輪播，移開後恢復。
- 進場動畫一律淡入，不使用側滑。
- 連結：tvOS 沒有 `SFSafariViewController`。`_self` 先交給 `onCampaignLink`，沒設定時與 `_blank`、`_external` 一樣用 `UIApplication.shared.open` 交給系統；系統開不了就略過，不顯示錯誤。點擊事件照常送出、活動照常關閉。
- 電視沒有捲動頁面：`reportScroll(_:)` 在 tvOS 不做任何事，以捲動深度為顯示時機的活動不會顯示。

tvOS 上不存在的 API（tvOS 沒有 WebKit 與 `SFSafariViewController`）：`CORA.shared.registerWebView(_:configuration:)`、`CORA.shared.syncWebViewCookie(for:in:)`、`WKWebView.loadWithCORA(_:completion:)`、`CORAWebViewBridge` 已停用的注入方法，以及 `CORA.shared.handleNotificationResponse(_:)`（tvOS 沒有 `UNNotificationResponse`）。`CORA.shared.externalBrowserURL(for:)` 與其他 API 與 iOS 相同。

---

## 7. WebView

App 開啟內嵌 WebView 時，SDK 可讓頁面內的 Web SDK 延續 App 的訪客身分，網址本身不會改變。

```swift
// 方式 A：由 SDK 載入
webView.loadWithCORA(URL(string: "https://{brand_domain}/article/1")!) { navigation in /* 可選 */ }

// 方式 B：自己載入
await CORA.shared.syncWebViewCookie(for: originalURL, in: webView.configuration.websiteDataStore)
webView.load(URLRequest(url: originalURL))
```

- 只對 https 且屬於 CORA 品牌網域的網址生效；其他網址、尚未取得永久 `cora_id`、或訪客已 opt-out 時，會原樣載入。
- WebView 已有不同的身分時不會覆寫，兩邊各自保留，之後靠登入（`collect`）收斂。
- App 的 `cora_id` 改變（`anonymize`、登入後 `profileSwitched`）後，**已開著的 WebView 頁面請重新載入**。
- **外部瀏覽器**（`SFSafariViewController` 等）不共用 App 的身分，需用 `CORA.shared.externalBrowserURL(for: originalURL)` 取得帶有身分的網址再開啟；活動的 `_blank` 連結已自動處理。
- 網域清單如需自訂，傳入 `CORAConfig.webViewAllowlist`。
- 舊的 `CORAWebViewBridge` 注入 API 已停用（no-op），請勿使用，改用 `loadWithCORA`。

---

## 8. 實驗旗標

```swift
let variant: String? = CORA.shared.getVariant("{experiment_key}")
let variant2: String? = await CORA.shared.getVariantAsync("{experiment_key}", timeout: 1.5)
```

- `getVariant`：同步。實驗設定尚未載入、或該實驗未對此品牌啟用時回傳 `nil`。
- `getVariantAsync`：最多等待 `timeout` 秒（預設 1.5），逾時回傳 control。首次啟動就要分流的畫面請用這個。

---

## 9. 與 mParticle 並行

CORA 與 mParticle 會並行一段時間，App 要**同時保留官方 mParticle SDK 與 CORA SDK**，在呼叫點各送一次（建議自行包一層，一次呼叫同時轉發兩邊）。

CORA **不提供**與 mParticle 同名的相容層：同名的類別或 module 會與官方 SDK 衝突，無法並存。並行結束後，移除 mParticle 那一邊的呼叫與相依即可。

下列對照表說明 mParticle 的每個 API 在 CORA 中對應哪個呼叫，以及兩邊行為的差異。

### 9.1 API 對照

| mParticle | CORA | 備註 |
|---|---|---|
| `start(with:)` | `configure(config:)` | |
| `logEvent(MPEvent)` | `track(eventType:properties:)` | 事件名稱與自訂屬性自行帶入；計時事件的時長要自行放進 `properties` |
| `logEvent(MPCommerceEvent)` | `track(eventType:properties:)` | CORA 沒有電商事件型別，自行定義事件名稱（例如 `purchase`）與商品欄位，並先在事件字典登記 |
| `logScreen` | `setScreen(_:)` | |
| `identity.identify` / `login` / `modify` | `collect(...)` | 身分對照見下表 |
| `identity.logout` | `anonymize` | |
| `user.setUserAttribute` | `setUserAttributes` | key 需先在後台屬性字典定義 |
| `user.setUserTag` | `setUserAttributes([tag: true])` | CORA 沒有 tag 概念，以布林屬性表示 |
| `user.removeAttribute` | `setUserAttributes([key: nil])` | |
| `user.incrementUserAttribute` | 自行計算後 `setUserAttribute` | CORA 沒有原子遞增 |
| `optOut` | `setOptOut` | |
| `upload()` | `flush()` | |

**身分類型對照**

| `MPIdentity` | CORA `collect` 欄位 |
|---|---|
| `.customerId` | `memberId` |
| `.email` | `email` |
| `.mobileNumber` | `phone` |
| `.other2`（若放的是 LINE UID） | `lineId` |
| 其他類型 | CORA 沒有對應欄位 |

### 9.2 行為差異

- **屬性的設定方式**：mParticle iOS 的 `userAttributes = [...]` 是整份取代；CORA 的 `setUserAttributes` 只更新傳入的 key，要移除請傳 `nil`。
- **使用者識別碼不同**：mParticle 用 `mpid`，CORA 用 `cora_id`，兩者互相獨立，沒有對應關係。請勿用其中一個推算另一個。
- **取得永久 `cora_id` 之前設定的屬性會被丟棄**（見 [§3.4](#34-使用者屬性)），請在 `onReady` 之後呼叫。
- **屬性 key 必須已在後台字典定義**，未知 key 或型別錯誤會被後端拒絕。
- **管道同意**：mParticle 的 `MPConsentState` 在 CORA 沒有對應，請用 `CORA.shared.optIn`（見 [§3.5](#35-optin管道同意)）。

### 9.3 CORA 沒有對應的 mParticle 功能

| 類別 | 說明 |
|---|---|
| Kit | CORA 沒有 Kit 機制；Firebase、Braze 等第三方整合仍由各自的 SDK 處理 |
| Push / Deep link | 推播通知與 deep link 處理由 App 自行負責 |
| Session | CORA 自行管理 session，不能設定逾時或自訂 session 屬性 |
| 診斷 | `leaveBreadcrumb`、`logError`、`logException`、`logLTVIncrease` 沒有對應 |
| 其他 | `switchWorkspace`、`dataPlanId` / `dataPlanVersion`、`addCustomFlag(s)`；WebView 身分延續請見 [§7](#7-webview) |

---

## 10. 已知限制

- **離開意圖（`exit_intent`）觸發不支援**：以此為顯示時機的活動不會在 App 內顯示。
- **捲動深度（`scroll_depth`）觸發**：需由 App 呼叫 `reportScroll(_:)`，否則不顯示；tvOS 一律不顯示。
- **嵌入式（inline）樣板尚未提供**。
- **自動 page_view 僅涵蓋 UIKit**：SwiftUI 畫面需手動 `setScreen`。
- **活動的頁面網址條件**：App 畫面使用 `https://ios.app/...`，與網站網址不同，後台需另設 App 版條件。
- **`setOptOut` 為 App 專屬 API**。
- **IDFA 需使用者授權 ATT**，未授權時只會送出 idfv。

---

## 11. 版本與更新

- **掌握新版本**：每次發版的內容都記在本 SDK 目錄的 `CHANGELOG.md`。在 GitHub repo 頁面選 Watch → Custom → Releases，即可收到新版通知。
- **釘住版本**：版本以 Git tag 標示（`MAJOR.MINOR.PATCH`）。請釘在特定 tag，不要追 `main`，升版時再自行評估與測試。
- **有新版時的提醒**：App 使用的 SDK 低於最新版時，只會在 debug 建置的 log 提醒，並附上更新說明連結（若有）；release 建置不會有任何提醒或行為改變。
- **低於最低支援版**：若 SDK 低於 CORA 設定的最低支援版，SDK 會自動停止所有蒐集與網路請求，直到您升級 SDK 後才恢復；停止前已存入本機佇列的事件會保留，升級後恢復補送。請在收到新版通知後及早安排升版。
- **程式端的處理**：停止期間呼叫會以 `CORAError.sdkVersionUnsupported` 失敗；一般情況不需特別處理，也不需要再自行重試，升級 SDK 後即恢復。
