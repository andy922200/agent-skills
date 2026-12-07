# 前端起手：Vue 3

用途：使用者已選定 Vue 3 作為前端技術線時，說明如何銜接 [vue-typescript-frontend](../../vue-typescript-frontend/SKILL.md)。
相關：[common.md](./common.md)（與框架無關的通用原則）、[SKILL.md](../SKILL.md)、[docker/common.md](../docker/common.md)。

## 原則：全面套用 vue-typescript-frontend，只列覆寫與補充

- Vue 3 前端的一切規範，包含套件管理工具與 i18n 架構的詢問、新專案的品質工具鏈與 scripts、目錄放置規則，全部以 [vue-typescript-frontend](../../vue-typescript-frontend/SKILL.md) 為正本，本檔不複述。
- **前置依賴**：動手前必須先讀取 [vue-typescript-frontend](../../vue-typescript-frontend/SKILL.md)（它又依賴 [typescript-standards](../../typescript-standards/SKILL.md)）。找不到這份 skill 時，停止並告知使用者需要先安裝，不憑記憶補規範。
- 環境設定、`config.json`、API 位址等通用原則見 [common.md](./common.md)。
- 本檔只有兩類內容：**覆寫**（與該 skill 衝突時以本檔為準）與**補充**（該 skill 沒涵蓋的起手接點）。該 skill 更新時，只需要檢查覆寫項是否仍成立。

## 覆寫

| 該 skill 的規則 | 為何不適用 | 本專案的做法 |
|---|---|---|
| 使用者可見文字與錯誤訊息一律走 i18n key | 設定載入失敗時，應用尚未掛載，i18n 可能未初始化 | **設定載入失敗畫面為例外**：以純 DOM 輸出，不使用 Vue 與 i18n |
| 資料請求走共用 Axios instance，不得散落直接呼叫 | 該 instance 的 `baseURL` 取自設定，不能用它載入設定本身 | 載入 `config.json` 使用原生 `fetch`，只此一處；共用 Axios instance 在設定載入完成後才建立，`baseURL` 取自設定 |

### 覆寫要寫進專案

規則見 [SKILL.md](../SKILL.md)「技術線檔的覆寫規則」。本技術線的做法：

- 寫進專案 `AGENTS.md` 的禁令：「設定載入失敗畫面不得改用 i18n」「不得用共用 Axios instance 載入 `config.json`」。
- 註解加在錯誤畫面與設定載入函式。

## 補充

| 項目 | 做法 |
|---|---|
| 專案 `AGENTS.md` | 後續開發未必會觸發 `vue-typescript-frontend` 與 `typescript-standards`，所以起手時在專案 `AGENTS.md` 寫明：Vue 與 TypeScript 一律依這兩份 skill，並把最常被漏掉的規則寫成可判斷的禁令，至少包含「數字字面值禁止底線分隔符（不寫 `60_000`，寫 `60000` 或 `10 * 60000`）」「禁止 `any` 與未告知的 `as`」。只寫禁令與連結，不複述整份規範；下方「覆寫要寫進專案」的禁令一併寫入 |
| 設定存取模組 | `src/lib/appConfig.ts`，依該 skill 的 `lib/` 放置規則與領域命名 |
| 載入時機 | 單頁式在 `src/main.ts` 掛載前載入並驗證；多頁靜態架構則**每個頁面入口**都要呼叫同一個載入函式 |
| 開發用 `config.json` | Vite 提供靜態檔的 `public/` 目錄；前後端並存時為 `app/public/config.json`，加入 `.gitignore`，範例檔 `config.example.json` 同目錄 |
| 驗證指令 | 使用該 skill 規定的 scripts；對應 [common.md](./common.md) 的五類，lint 為 `lint`、格式檢查為 `format:check`、型別檢查為 `type-check`、Unit Test 為 `test-vitest`、build 為 `build` |
| 設定驗證 | 手寫型別守衛，驗證必要欄位與型別，不新增驗證函式庫 |
| Unit Test | 設定載入函式要能以假資料測試，Unit Test 不依賴真實的 `config.json` |
| E2E 與 CI | **先問**使用者 E2E（`test-e2e`）是否在 CI 執行，不設預設，沒回答前不寫進流程。要執行時，CI 先安裝瀏覽器與其系統相依（用專案的套件管理工具執行 Playwright 的 `install --with-deps`，語法查最新文件），再由 `config.example.json` 產生 `config.json`（E2E 會自動啟動 Vite dev server）。不執行時告知使用者：合併與部署前不會自動驗證 E2E |
| i18n 為多頁靜態架構時 | 部署路徑與 rewrites 會影響前端容器如何提供靜態檔與 `config.json`，需一併在 [docker/common.md](../docker/common.md) 評估；單頁式不受影響 |

### 設定載入失敗畫面

- 以純 DOM 輸出，**不使用 Vue 元件與 i18n**，這是對 i18n 規則的明確例外，只限這個畫面。
- 畫面只顯示簡短的「應用程式設定載入失敗」；詳細原因（缺哪個檔案或欄位）輸出到 console。
- 開發模式額外在畫面顯示詳細原因與 `README.md` 啟動步驟的指引。
- 畫面與 console 訊息使用繁體中文，技術識別字（例如 `config.json`）保持英文。
