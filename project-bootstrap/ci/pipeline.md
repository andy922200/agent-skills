# CI 流程總覽

用途：說明專案需要哪些流程，以及同一份映像如何逐層升級各環境。平台無關，各平台的語法見 [index.md](./index.md) 所列的平台檔。
相關：[index.md](./index.md)、[environments.md](./environments.md)、[SKILL.md](../SKILL.md)、[docker/common.md](../docker/common.md)。

## 流程規劃

| 流程 | 觸發 | 內容 |
|---|---|---|
| CI | Pull Request、推送到主分支 | 依 lockfile 嚴格安裝、lint、格式檢查、型別檢查、測試、build，見下節。E2E 是否在 CI 執行依前端技術線檔（Vue 見 [frontend/vue.md](../frontend/vue.md)），執行前要先由範例檔產生 `config.json`（見 [frontend/common.md](../frontend/common.md)）；有 migration 時，對拋棄式資料庫先套用 migration 再測試（見 [migration.md](./migration.md)） |
| 建置與推送 | Pull Request 只建置驗證；**主分支每次推送且檢查通過**才推送 | 後端與前端容器產出映像，使用 [docker/common.md](../docker/common.md) 的 Dockerfile；前端用靜態託管時，產出的是建置產物，不是映像 |
| 部署 | 依環境層級逐層升級，見下節 | 依 [docker/common.md](../docker/common.md) 選定的後端部署目標決定。單台主機見 [deploy-single-host.md](./deploy-single-host.md)；雲端容器服務見 [deploy-cloud-container.md](./deploy-cloud-container.md)。前端用靜態託管時，見 [deploy-static-hosting.md](./deploy-static-hosting.md) |

## 檢查項目與把關

- 前端與後端各自執行自己的檢查，一邊有不代表另一邊也有。
- CI 只執行檢查用的指令，不執行會改寫原始碼的指令（例如帶自動修正的 lint）。
- 專案缺某一項指令或工具時，告知使用者，由使用者決定補上或不檢查。不得默默跳過，也不放永遠成功的空指令。決定不檢查的項目記在 `AGENTS.md`。
- 相依漏洞、密鑰與映像掃描要不要加入、哪個嚴重度擋合併與部署，由使用者決定，見 [security-standards/dependencies.md](../../security-standards/dependencies.md)。
- **建置推送與部署只在同一個 commit 的必要檢查通過後執行。** 合併保護只擋 PR，直接推送或保護功能不可用時，沒有這一層，檢查失敗的程式仍會部署。

## 同一份映像升級環境

前後端映像都**只 build 一次**，各環境使用同一份，只換設定。前端用靜態託管時沒有映像，「同一份」指**同一份建置產物**，各環境只換 `config.json`。環境層級與名稱見 [SKILL.md](../SKILL.md)。

1. 主分支每次推送，必要檢查通過後建置並推送到 registry，映像以 git commit 識別；**建置時不產生、也不烤入任何環境專屬設定**，包含前端的 `config.json`。
2. 部署到最低一層環境，使用上一步的映像。
3. 該環境驗證通過後，**自動**把**同一份映像**（同一個 tag 或 digest）部署到下一層，一路升級到 `production`，升級過程都不重新 build。其中 `production` 需要人工核准才會部署，見 [environments.md](./environments.md)。
4. **「驗證通過」的最低標準**：該環境部署後，以實際網域呼叫健康檢查端點成功。專案若有更完整的驗證（例如在該環境執行冒煙測試），可以另外加，由使用者決定，不寫成必要條件。任何一層驗證失敗，後面的環境都不會部署。
5. 每個環境的設定值由部署步驟交給容器；前端容器如何據此產生 `config.json`，見 [docker/common.md](../docker/common.md)。
6. 各環境設定值放哪裡，見 [environments.md](./environments.md)。

## 通用原則

與 CI 平台無關：

- Node 版本等執行環境版本與本機、Docker 使用同一來源，不在流程中另寫一份。
- 機密只透過 CI 平台的機密機制傳入，不印在日誌，不寫進流程檔。
- monorepo 使用路徑過濾，避免前端改動觸發後端流程。過濾條件要包含共用檔案（lockfile、流程檔本身、部署檔），否則改了這些檔案卻不會觸發，例如改了部署設定卻沒有部署。過濾寫在哪一層會影響合併保護，見各平台檔。
- 主分支受保護：PR 的 CI 必須通過才可合併。否則 CI 失敗的 PR 也能合併，主分支停在檢查不過的狀態，之後的改動都建在它上面。具體設定位置依平台，見各平台檔；該功能在私有儲存庫是否可用依方案而定，實作時查最新文件。
- **失敗通知**（必問決策，見 [SKILL.md](../SKILL.md)）：CI 或部署失敗時要通知誰、用什麼管道，**動手前必須詢問使用者**，不設預設。只靠平台預設通知時，通常只有觸發者看得到，部署失敗可能沒人注意，要把這個限制告知使用者。

平台專屬的原則（權限、並行控制、快取、版本固定）見各平台檔，GitHub 見 [github-ci.md](./github-ci.md)。
