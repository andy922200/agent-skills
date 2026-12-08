---
name: project-bootstrap
description: >-
  從零開始建立新專案，或把前端、後端、Docker 部署、CI 逐步導入既有專案時使用，負責流程調度：新專案先釐清必問決策，再依序建立文件、前端、後端、Docker 部署與 CI（先問遠端與 CI 平台）；既有專案先唯讀盤點、評估可行性，使用者選定後才逐項導入。常見觸發句式：「新專案」、「從頭開始」、「專案起手」、「建立專案骨架」、「初始化專案」、「依規格建專案」、「加 Dockerfile」、「加 GitHub Actions」、「建 CI」、「既有專案導入」、「幫現有專案加 Docker」、「幫現有專案補 CI」、「把這個專案套用規範」。SKIP：既有專案的單一功能開發、只改 Vue 元件或頁面（用 vue-typescript-frontend）、只寫或拆 AGENTS.md（用 agents-md-authoring）、只查文件是否過時（用 agent-docs-audit）、commit 與 PR 撰寫。規範：必問決策逐項確認後才動手；細節規範只連結不複述；指令實際跑過才算完成；新增指令或目錄時當下同步文件。
---

# project-bootstrap

## 何時使用

- 從零建立新專案，或依一份規格開始建置。
- 把前端、後端、Docker 部署、CI 逐步導入已存在的專案，走 [start-flow/existing-project.md](./start-flow/existing-project.md)。
- 為專案首次加入 Docker 部署或 CI（例如 GitHub Actions）。

**不適用**：既有專案的單一功能開發、只改前端元件、只處理文件或 git。這些交給對應的 skill，見「與其他 skill 的關係」。

## 動手前先讀

先判斷這次要做的事，讀對應檔案；跨領域任務讀多份。先依「先判斷走哪條流程」讀對應的流程檔，再依其指示讀領域檔。

| 要做的事 | 先讀 |
|---|---|
| 前端起手（**先問技術線**、通用原則） | [frontend/common.md](./frontend/common.md) |
| 後端起手（**先問技術線**、通用原則） | [backend/common.md](./backend/common.md) |
| 部署與容器化（**先問後端部署目標與前端提供方式**、通用原則） | [docker/common.md](./docker/common.md) |
| CI、映像建置、部署流程（**先問遠端與 CI 平台、映像 registry、失敗通知**） | [ci/index.md](./ci/index.md) |

## 必問決策

以下項目模型不得自行假定。規格已寫明的直接採用，沒寫明的逐項詢問使用者，答覆後才動手。既有專案則先從現況推出答案請使用者確認，不重問，見 [start-flow/existing-project.md](./start-flow/existing-project.md)。

| 決策 | 說明 |
|---|---|
| 專案型態 | 單前端、前後端分離、或 monorepo。前後端並存且使用者沒有偏好時，建議同一個 repo、前後端分資料夾 |
| 環境層級 | 動手前先問使用者要幾層。可用的名稱為 `local`、`dev`、`staging`、`production`，依使用者選的層數取用。名稱在前端、後端、compose、CI 全專案統一，不混用 `stage`、`prod` 等別名。前端、後端、Docker、CI 都以此為正本 |
| 前端技術線 | 見 [frontend/common.md](./frontend/common.md)，沒回答前不得開始前端 |
| 後端技術線 | 見 [backend/common.md](./backend/common.md)，沒回答前不得開始後端 |
| 前端錯誤收集 | 動手前先問使用者是否要收集前端錯誤，不設預設。要收集時送到專案以外的錯誤追蹤服務（第三方或自行架設），與本專案的後端無關，見 [frontend/common.md](./frontend/common.md) |
| 後端錯誤追蹤 | 動手前先問使用者是否要把後端錯誤送到錯誤追蹤服務，不設預設。要使用時送到專案以外的服務（第三方或自行架設），日誌仍照規則輸出，見 [backend/common.md](./backend/common.md)。前端與後端可以共用同一個服務，由使用者決定 |
| 資料庫 | 種類與本機開發方式。使用者沒有指定時，關聯式建議 PostgreSQL、非關聯式建議 MongoDB；使用者有指定就依其選擇 |
| 後端部署目標 | 單台主機 + docker compose，或雲端容器服務，見 [docker/common.md](./docker/common.md)，沒回答前不得開始部署相關工作。選單台主機後的追問（是否與其他專案共用主機等）見 [docker/single-host-compose.md](./docker/single-host-compose.md)「動手前必問」 |
| 環境之間的隔離 | 各環境各自獨立、`production` 獨立其餘共用、或全部共用同一份資源。沒有偏好時說明取捨並建議 `production` 獨立，由使用者決定。影響部署目錄、專案命名與同機規則，見 [docker/common.md](./docker/common.md)「環境之間的隔離」；對單台主機部署的命名與目錄影響見 [docker/single-host-compose.md](./docker/single-host-compose.md) |
| 前端提供方式 | 前端容器，或靜態託管。與後端的部署目標是兩個獨立的決定，沒有偏好時列出取捨，由使用者決定，見 [docker/common.md](./docker/common.md)。選靜態託管時，前端容器的相關規則整段不適用 |
| 對外接入方式（部署目標為單台主機 + compose 時） | 共用反向代理容器，或出站隧道。沒有偏好時列出取捨，由使用者決定，見 [docker/single-host-compose.md](./docker/single-host-compose.md) |
| 映像 registry | 決定映像推送與部署 workflow 的寫法 |
| 遠端與 CI 平台 | 程式碼放在哪個平台（例如 GitHub、GitLab），CI 通常用同一個平台，不設預設，沒回答前不得開始 CI 相關工作。目前只有 GitHub 有專屬文件，其他平台的語法請使用者提供，見 [ci/index.md](./ci/index.md) |
| 失敗通知 | CI 或部署失敗時要通知誰、用什麼管道，不設預設，沒回答前不得開始 CI 相關工作。只靠平台預設通知時，通常只有觸發者看得到，要把這個限制告知使用者，見 [ci/pipeline.md](./ci/pipeline.md)「通用原則」 |

只在特定情境才會問到的決策，放在各自檔案的「動手前必問」或對應段落，不列在上表，例如 migration 逾時與備份時效（[ci/migration.md](./ci/migration.md)）、CI 連到主機的方式（[ci/deploy-single-host.md](./ci/deploy-single-host.md)）、單台主機的目錄與共用情境（[docker/single-host-compose.md](./docker/single-host-compose.md)）。

## 先判斷走哪條流程

| 情況 | 讀 |
|---|---|
| 從零建立新專案 | [start-flow/new-project.md](./start-flow/new-project.md) |
| 專案已存在，要逐步導入前端、後端、Docker、CI | [start-flow/existing-project.md](./start-flow/existing-project.md) |

流程檔會指示要讀哪些領域檔；必問決策表在本檔，兩條流程共用。

## 技術線檔的覆寫規則

技術線檔（`frontend/`、`backend/` 底下各技術線）全面套用對應的規範 skill，只列「覆寫」（衝突時以技術線檔為準）與「補充」，不複述規範 skill 的內容。

- 覆寫要寫進**該專案自己的 `AGENTS.md`**，寫成可判斷的硬性禁令，並在對應的程式碼加一行註解說明原因。因為後續開發時觸發的是規範 skill，看不到本 skill 的覆寫，agent 可能把例外「順手修正」成違規。
- 規範 skill 更新時，檢查覆寫項是否仍成立。

## 撰寫本 skill 的約定

- 不寫死特定供應商的產品名稱（雲端平台、儲存、資料庫等產品線），一律用通用名稱描述需求，例如「雲端 VM／VPS」「物件儲存」「託管資料庫」。供應商的產品與操作隨時會變，使用者選定後當下查最新文件。
- nginx、Apache 這類軟體可以當作範例，但標明為示意，以使用者的實際環境為準。
- 不寫版本號，沒跑過的檢查如實說明。

## 與其他 skill 的關係

- **前置依賴**：各技術線檔依賴對應的規範 skill，需要一併安裝，`install.sh --skills` 不會自動帶上；找不到時停止並告知使用者，不憑記憶補規範。
  - Vue 3 前端：`vue-typescript-frontend`（它又依賴 `typescript-standards`）。
  - Node.js + TypeScript 後端：`typescript-standards`。
- 修 bug、build 失敗、容器起不來、CI 紅燈：`reproduce-then-fix`。起手與導入時把它寫進目標專案的 `AGENTS.md`，一併安裝，`install.sh --skills` 不會自動帶上。
- 併發、重複送出、做到一半失敗、資料過時等失敗情境（前端與後端的寫入、非同步載入、快取）：`fullstack-failure-check`。起手與導入時把它寫進目標專案的 `AGENTS.md`，一併安裝，`install.sh --skills` 不會自動帶上。
- 資安（注入、XSS、登入與授權、濫用防護、相依套件、環境隔離、AI agent 權限界線）：`security-standards`。起手與導入時把它寫進目標專案的 `AGENTS.md`，一併安裝，`install.sh --skills` 不會自動帶上。
- Vue 3 前端的實作規範：`vue-typescript-frontend`。本 skill 只處理起手接點。
- TypeScript 型別與命名規範：`typescript-standards`。
- 寫、精簡、拆分 `AGENTS.md`：`agents-md-authoring`。
- 建置後查核文件與程式是否一致：`agent-docs-audit`。
- commit 訊息：`git-commit-msg`；PR 描述：`pull-request-writing`。

## 完成前檢查

- [ ] 必問決策都已確認，沒有自行假定
- [ ] README 與 `AGENTS.md` 只寫已存在或已確定的事，規格只以連結引用
- [ ] 文件裡的指令、路徑已實際執行或確認存在
- [ ] README 有新手能照做的本機啟動步驟，且實際照著跑過一次
- [ ] 沒有在本 skill 或專案文件中重複敘述前端與 TypeScript 規範
- [ ] `.env` 類檔案未提交，只提交 `.env.example`
- [ ] 沒跑的檢查如實說明，不當成通過
