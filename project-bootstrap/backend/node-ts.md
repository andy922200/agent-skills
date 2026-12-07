# 後端起手：Node.js + TypeScript

用途：使用者已選定 Node.js + TypeScript 作為後端技術線時，說明如何銜接 [typescript-standards](../../typescript-standards/SKILL.md)。
相關：[common.md](./common.md)（通用原則與技術線選擇）、[SKILL.md](../SKILL.md)、[docker/common.md](../docker/common.md)、[ci/index.md](../ci/index.md)。

## 原則：全面套用 typescript-standards，只列覆寫與補充

- 型別安全、型別匯入、函式介面與可設定值、命名、數字字面值等規範，全部以 [typescript-standards](../../typescript-standards/SKILL.md) 為正本，本檔不複述。
- **前置依賴**：動手前必須先讀取該 skill。找不到時，停止並告知使用者需要先安裝，不憑記憶補規範。
- 通用原則（設定驗證、環境名稱、健康檢查、CORS 等）見 [common.md](./common.md)。
- 本檔只有兩類內容：**覆寫**（與該 skill 衝突時以本檔為準）與**補充**（該 skill 沒涵蓋的起手事項）。該 skill 更新時，只需要檢查覆寫項是否仍成立。

## 覆寫

目前沒有與 `typescript-standards` 衝突的項目。日後出現衝突時列在這裡，並依 [SKILL.md](../SKILL.md)「技術線檔的覆寫規則」處理。

## 補充

「先問」表示動手前必須詢問使用者，不得自行假定；「已定案」表示本檔已決定的做法。

| 項目 | 做法 | 狀態 |
|---|---|---|
| 套件管理工具 | 先問使用者；專案已有 lockfile 或 `packageManager` 設定時沿用，要切換先取得許可 | 先問 |
| Web 框架 | 例如 Express、Fastify、NestJS、Hono | 先問 |
| 模組格式 | 使用 ESM（`typescript-standards` 不允許 `.cjs`）；工具設定檔能用 TypeScript 就用 TypeScript，確實需要 JavaScript 時只用 `.mjs` | 已定案 |
| tsconfig | `strict` 由 `typescript-standards` 規定；輸出目錄與模組解析方式寫進 `AGENTS.md` | 已定案 |
| 設定模組 | 啟動時一次讀取 `process.env` 並驗證，產出具型別的設定物件，其他程式碼不直接讀 `process.env`；可由使用者調整的數值由設定提供並有合理預設值（符合 `typescript-standards` 的可設定值規則） | 已定案 |
| 設定與請求資料驗證 | 外部資料先以 `unknown` 接收再驗證；手寫型別守衛或使用 schema 驗證函式庫 | 先問 |
| 專案 `AGENTS.md` | 後續開發未必會觸發 `typescript-standards`，所以起手時在專案 `AGENTS.md` 寫明：TypeScript 一律依 `typescript-standards`，並把最常被漏掉的規則寫成可判斷的禁令，至少包含「數字字面值禁止底線分隔符（不寫 `60_000`，寫 `60000` 或 `10 * 60000`）」「禁止 `any` 與未告知的 `as`」。只寫禁令與連結，不複述整份規範 | 已定案 |
| 環境名稱 | 不用 `NODE_ENV` 表示環境（它是建置與執行模式，語意不同），使用 [common.md](./common.md) 定義的 `APP_ENV` | 已定案 |
| lint 與格式工具 | 例如 ESLint 搭配 Prettier、Biome；專案已有設定時沿用。前後端在同一個 repo 時，一併問是否與前端用同一套。選定後實際安裝並設定，不放永遠成功的空 script | 先問 |
| 指令名稱 | `dev`、`build`、`start`、`lint`、`format`、`format:check`、`type-check`、`test`，以 `package.json` 為準。檢查用的 `lint`、`format:check`、`type-check` 不得改寫原始碼；修正只放在 `format` 或 `:fix` 結尾的指令 | 已定案 |
| Node 版本 | 以 `.nvmrc` 為正本（實際使用的版本），本機與 CI 從它讀取；Dockerfile 無法讀檔，由 CI 讀取後以 build 參數傳入基底映像版本。`package.json` 的 `engines` 只標註最小可用範圍，作為相容性下限，不當作實際版本 | 已定案 |
| 日誌套件 | Pino：輸出 JSON 到標準輸出，用它的遮蔽選項（依欄位路徑）處理敏感欄位，遮蔽路徑不得由使用者輸入決定；Web 框架的請求日誌與請求識別碼用 Pino 對應的整合套件，依所選框架查最新文件。規則見 [common.md](./common.md) | 已定案 |
| 測試框架 | 例如 Vitest | 先問 |
| 資料存取 | Prisma、TypeORM 或原生指令，見下節 | 先問 |

## 資料存取

不設預設，動手前必須先詢問使用者。使用者沒有偏好或回答不確定時，列出下表取捨讓使用者選，不自行定案。資料庫種類的建議見 [SKILL.md](../SKILL.md) 必問決策。

| 選項 | 取捨 |
|---|---|
| Prisma | 由 schema 產生型別，內建 migration：開發用 `migrate dev`，CI 與正式環境用 `migrate deploy`（只套用已提交的 migration，不產生新檔）。適合重視型別與 migration 流程的新專案 |
| TypeORM | 以 entity 類別（裝飾器）定義，搭配 NestJS 的專案常見。用於 MongoDB 時，`query` 與 `transaction` 這類 SQL 方法不支援 |
| 原生指令（SQL 或官方 driver） | 控制最多，但沒有 migration，要另外選工具，並自行維護型別。適合特殊或效能關鍵的查詢，不建議當整個資料層的主力 |

規則：

- 選了 ORM 或 migration 工具，migration 必須納入 CI 與部署流程，並在新版程式上線前套用，見 [ci/migration.md](../ci/migration.md)。
- 資料層的型別由工具產生或驗證，不以 `any` 或未告知的 `as` 繞過，符合 `typescript-standards`。
- 即使選了 ORM，特殊查詢仍可使用原生指令，但要有明確型別，並放在資料層內，不散落在業務程式。
- 使用 MongoDB 時，動手前先查當下文件，確認所選工具對 MongoDB 的支援範圍（含 migration），不憑本檔判斷。
- 指令名稱與語法會隨版本變動，實作時查最新文件。

## 查文件

涉及特定函式庫的 API、設定或版本差異時，實作當下查最新文件，不把函式庫的用法寫死在本檔。
