# Changelog

All notable changes to CORA iOS SDK are recorded here.
Format: [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).
Versioning: [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.5.0] - 2026-12-17

### Added
- `anonymize(forgetDevice:)`：傳 `true` 時登出後產生完全獨立的新 profile，不會再依裝置特徵連回登出前的 profile；預設 `false`，行為與先前一致

## [1.4.1] - 2026-12-14

### Removed
- install 回報不再送舊欄位 `push_token`，只送 `push_tokens`（後端自 SPEC-003 v0.19.20 起以 `push_tokens` 為準，同帶時忽略 `push_token`）；升級後第一次啟動會重報一次 install（fingerprint 改變）

## [1.4.0] - 2026-12-12

### Added
- `setScreen` 新增 `properties: [String: Any]?`，自訂屬性併入該次 `page_view`；`url`、`path`、`screen`、`page_location`、`page_path`、`page_referrer` 不可覆寫，非空字串的 `page_title` 取代預設標題，`category` 參數優先於 `properties["category"]`

### Removed
- 不再於通知權限 granted 時自動寫入推播同意；`optIn(channel: "push")` 直接回 `false`、不送出請求。App Push 只看系統通知權限與 token，App 內的「接收行銷推播」開關被使用者關掉時，改為對每一種 token 呼叫 `setPushToken("", provider:)`，再打開時傳回 token（SPEC-011-app-push-gaps §4.4）

## [1.3.0] - 2026-12-03

### Added
- 裝置類型新增電視：tvOS 上 `CampaignDevice` 回 `.tv`、事件帶 `device_form: "tv"`、`os` 回報 `tvOS`（App 事件 context 1-1-0）。`CampaignDevice` 新增 case，App 端若對它做完整列舉的 `switch` 需補上 `.tv`
- 裝置綁定（SPEC-027 B2）：保存後端 `GET /api/v1/identity` 核發的 install secret（Keychain，存取等級與 Keychain access group 同 `cora_id`，`kSecAttrAccessibleAfterFirstUnlock`），之後每個帶 `X-Cora-Client-Id` 的請求加上 `X-Cora-Install-Secret`。App 不需要任何設定，也沒有讀取 secret 的公開 API
- collect / opt-in / anonymize 收到 403 `IDENTITY_DEVICE_NOT_BOUND` 時，自動呼叫一次 `GET /api/v1/identity` 取得或更新 secret 後重送一次；後端改發新 `cora_id` 時一併採用
- 支援 tvOS 15.0 以上（SPM `.tvOS(.v15)`、podspec `tvos.deployment_target`，XCFramework 加入 Apple TV 切片）。行銷活動在 Apple TV 上可完全用遙控器操作（SPEC-010 §4.4.6）：出現即取得焦點且焦點不離開活動；初始焦點依序為按鈕、整張可點的卡片、Email 輸入框、關閉鈕；select 等同點擊；Menu 等同關閉鈕（鍵盤開著時先收鍵盤）；輪播左右切換並循環、圓點可聚焦、焦點在輪播時暫停自動輪播；取得焦點的元件放大並加陰影；關閉後焦點回到原本 App 元件
- tvOS 連結：沒有 `SFSafariViewController`，`_self` 先交給 `onCampaignLink`，未設定時與 `_blank` 一樣改用 `UIApplication.shared.open`，開不了就略過；`reportScroll(_:)` 在 tvOS 不做任何事
- tvOS 不提供 WebView 相關 API（`registerWebView`、`syncWebViewCookie`、`WKWebView.loadWithCORA`、`CORAWebViewBridge` 已停用的注入方法）與 `handleNotificationResponse(_:)`；iOS 行為不變

### Changed
- 改以預編譯 XCFramework 發佈：SPM 改用 binary target，CocoaPods 改用 `:podspec =>` 指向該版本的 podspec（舊的 `:git` / `:tag` 寫法不再適用），API 與行為不變
- `GET /api/v1/identity` 一次只送一個，後一個等前一個的回應寫入本機後才送出（輪替期間並行會讓先存到的 secret 被撤銷）
- `reset()` 會連同 install secret 一起清除

## [1.2.0] - 2026-11-29

### Added
- 推播：自動收集推播 token，App 不需改現有推播寫法（SPEC-011-app-push-multichannel §4）
  - 自動加掛 App Delegate 的 `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` 取得 APNs device token；一定先呼叫 App 原本（含其他 SDK 已掛）的實作，同一類別只掛一次；App Delegate 靠訊息轉發回應時不加掛。Info.plist 設 `CORAAppDelegateProxyEnabled = NO` 可關閉，改用 `setAPNsToken(_:)` 轉交（視同自動收集）
  - App 有 Firebase iOS SDK 時，執行期讀取 Firebase 的 APNs token、FCM token 與 Firebase Installation ID（不在編譯期依賴 Firebase）
  - 通知權限已授權但這次啟動 App 沒註冊遠端通知時，SDK 補呼叫一次 `registerForRemoteNotifications()`（不跳權限詢問）。Info.plist 設 `CORAAutoRegisterForRemoteNotifications = NO` 可關閉
  - APNs 環境依 `embedded.mobileprovision` 的 `aps-environment` 判斷（`development` = `sandbox`，其他或沒有該檔 = `production`；模擬器一律 `sandbox`）
- 推播：新增 `CORAPushProvider`（`apns` / `fcm` / `fcmFID` / `expo`）、`setPushToken(_:provider:)` 與 `setAPNsToken(_:)`；手動傳 `""` 清除該種 token，且在出現新值（與清除當下已知的 token、最後一次自動取得的 token 都不同）之前不會被自動收集填回；清除前從沒取得過 token 時，清除後自動取得的第一個也不寫入；清除狀態在 `anonymize` / `reset` 後保留
- install 回報新增 `push_tokens`（每種 token 一筆，含 `source: auto | manual`，`apns` 另帶 `environment`），同時保留舊欄位 `push_token`（= FCM token）給舊版後端

### Changed
- `setPushToken(_:)` 簽名與行為不變，等同 `setPushToken(_:provider: .fcm)`

## [1.1.0] - 2026-11-25

### Added
- 推播：新增 `setPushToken(_:)`，把 FCM token 與系統通知權限隨 install 回報（token 或權限變更即重報；未設定 token 時不帶欄位，`""` 清除）；權限為 granted 時自動登記 push 同意（只送一次，權限關閉不寫 false）
- 推播：新增 `handleNotificationResponse(_:)` 與 `setNotificationClickHandler(_:)`，點擊帶 `cora.message_id` 的通知時送出 `notification_click` 並回呼 App 開頁
- 行銷活動：Email 收集活動支援興趣訂閱主題。串接 2 份以上名單時顯示主題勾選（至少勾一個才能送出）、只有 1 份時直接訂閱該份；送出後寫入所選名單，不登記品牌電子報同意。預覽活動只記錄 Email、不寫入名單

### Changed
- 最低支援版本從 iOS 15.0 降到 iOS 13.0
- **行為變更**：WebView `cora_id` cookie 與 `externalBrowserURL(for:)` 的 `_cora_link` 不再退回內建網域 `[".tvbs.com.tw"]`。未設定 `webViewAllowlist` 時只用 `GET /api/v1/sdk/config` 的 `cookie_domains`（請求失敗時沿用上次的快取）；沒有快取、或伺服器回空清單時，不寫 cookie、不加 `_cora_link`，避免把 `cora_id` 寫進其他集團的網站（SPEC-001 v0.7.6 §4.2）。`webViewAllowlist: []` 現在代表不對任何網域帶入身分（原本退回內建網域）
- **行為變更**：`CORAWebViewBridge(cookieDomains:)` 的預設值改為空陣列，空清單不再退回 `.tvbs.com.tw`，不比對任何網址
- `CampaignViewActions.onEmailSubmit` 多帶 `listIds`（所選名單 id）參數；用 `CORACampaignCenter` 的 App 不受影響，自行以 `CampaignOverlayPresenter` 呈現活動的 App 需改成兩個參數
- **行為變更**：`GET /api/v1/sdk/config` 的回應沒帶 `cookie_domains` 時，保留上次快取的清單，不再用空清單覆蓋，與 Android 一致；這種回應的背景更新比照失敗，10 分鐘內不重試

### Deprecated
- `CORAWebViewBridge.defaultCookieDomains`：保留以維持相容，但值改為空陣列（原為 `[".tvbs.com.tw"]`，**行為變更**）。請自行傳入網域清單，或交由伺服器的 `cookie_domains` 決定

## [1.0.1] - 2026-11-14

### Fixed
- 站內活動：首次安裝（或 anonymize 後）取得永久 `cora_id` 之前回報的畫面，取得後會用原本的畫面參數補查活動；先前要換到別的畫面才會出現

## [1.0.0] - 2026-11-12

### Added
- 隨附 Apple 隱私清單（`PrivacyInfo.xcprivacy`），只宣告必要的 UserDefaults 存取理由，可通過 App Store 上架檢查
- 支援以 CocoaPods 安裝（`CORAIdentitySDK`、`CORACampaigns`），原始碼安裝、相容 `use_frameworks!`
- 以 Swift Package Manager 安裝，`CORAConfig` 一次完成初始化
- 身分 API：取得 `cora_id`、送出識別資料（collect）、登出（anonymize）、設定使用者屬性
- 管道同意（optIn）與全面停止蒐集（setOptOut）
- 自動 `page_view` 畫面追蹤，也可用 `setScreen` 手動指定或覆寫
- 裝置識別碼：自動帶入 idfv，可選擇搭配 IDFA（ATT 授權後），並支援以 Keychain Access Group 在同組 App 間共用 `cora_id`
- 行銷活動：支援多種樣板，連結開啟方式可在後台設定
- 行銷活動：連結開啟方式新增「以外部瀏覽器開啟」，點擊後離開 App、以手機預設瀏覽器開啟（不經 `onCampaignLink`，網址同樣帶 `_cora_link` 以延續 `cora_id`）
- WebView 內網頁與 App 共用同一個 `cora_id`
- 實驗旗標（A/B 分流）
- SDK 版本控管：每個請求帶 `X-Cora-SDK-Version`；低於後台設定的最新版時在 Debug console 提醒升級（附版本說明連結），低於最低支援版時 SDK 自動停止所有網路請求（已排入佇列的事件保留不送、公開 API 照常回應不 crash），後台調降最低版或升級 SDK 後自動恢復
