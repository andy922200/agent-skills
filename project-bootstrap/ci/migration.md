# 資料庫 migration

用途：專案使用 migration 工具時，部署流程中 migration 的順序與規則。平台無關。
相關：[index.md](./index.md)、[pipeline.md](./pipeline.md)、[backend/node-ts.md](../backend/node-ts.md)。

只在專案使用 migration 工具時套用，選擇見 [backend/node-ts.md](../backend/node-ts.md)。

- **部署順序**：每個環境部署時，先對該環境的資料庫套用已提交的 migration，成功後才部署新版容器；migration 失敗就中止部署。
- **只套用、不產生**：CI 與各環境只套用已提交的 migration 檔，不在這些環境產生新的 migration。
- **避免同時 migrate**：同一環境同一時間只有一個 migrate 在執行，且不取消進行中的 migrate。並行控制的寫法依 CI 平台，GitHub 見 [github-ci.md](./github-ci.md)。
- **向後相容**：migration 先於新程式上線，期間舊版程式仍在執行，所以 migration 必須與前一版程式相容（先擴充、後收斂），不在同一次部署做破壞性變更。
- **CI 測試**：Pull Request 的 CI 對拋棄式資料庫先套用 migration，再執行測試。
- **唯一路徑**：migration 只能經由這個流程套用到本機以外的各環境，不手動連線執行。
- 資料庫連線字串屬於密鑰，走 CI 平台的機密機制。

## 只往前，不回頭

- 已套用到任何環境的 migration，**不修改、不刪除、不重新排序**，也**不用 down migration 回滾**。
- 回滾應用程式：部署舊版映像，見 [deploy-single-host.md](./deploy-single-host.md) 的回滾。因為 migration 與前一版程式相容，資料庫結構不需要改回去。
- 修正已套用的 migration 錯誤：寫一個**新的** migration，不執行 down。
- 理由：down 腳本很少被認真測試，而且常會刪除資料（例如新增的欄位被刪掉，這段期間寫進去的資料跟著消失）。
- `local` 不受限，可以自由使用 down 或重置資料庫。

## 套用前的備份（`production`）

只針對 `production`，非 production 環境不要求：

- **一般 migration**：依既有的排程備份，部署前**確認最近一次備份存在，且在可接受的時間內**。「可接受的時間」是專案能容忍遺失多少資料的決定，**動手前必須詢問使用者**，不設預設值、不替使用者假定。
- **破壞性 migration**（刪除欄位或資料表、改欄位型別、批次修改資料）：部署前**必須先備份並確認成功**，才可以套用。
- 「破壞性」由寫 migration 的人在 PR 描述中標註，審查者確認。skill 不寫死判斷標準，只要求必須標註。
- 備份機制必須事先存在，skill 不建立。沒有備份機制時，告知使用者，不繼續。備份要實際做過還原演練才算數，見 [docker/common.md](../docker/common.md)「通用原則」。

## 單台主機：migration 在哪裡跑

資料庫不發布連接埠（見 [docker/single-host-compose.md](../docker/single-host-compose.md)），CI 從外部連不到，所以 migration 在**主機上**執行：

- 部署時，CI 透過 SSH 連到主機，用**這次要部署的新版映像**執行一個一次性容器，只跑 migration，**成功後才啟動新版服務**。部署中的位置見 [deploy-single-host.md](./deploy-single-host.md)。
- migration 失敗就中止部署，舊版服務不受影響，繼續運行。
- **不在應用容器啟動時自動 migrate**：那樣舊容器已被換掉才開始 migrate，失敗會直接中斷服務，也難以避免多個容器同時 migrate。
- 映像內必須有 migration 工具與 migration 檔，Dockerfile 要明確處理（有些工具預設只裝在開發相依套件）。做法依所選的資料存取工具，查該工具最新文件，不憑記憶寫。
- **連線時間（逾時）必須詢問使用者**：單次 migration 預期最久要多久，CI 的連線逾時與保持連線的設定依此決定。不替使用者假定時間，也不使用預設值。超過預期時間時，視為失敗並中止部署。

## 雲端容器服務

託管資料庫通常在私有網路內，migration 在平台上以一次性工作執行，做法見 [deploy-cloud-container.md](./deploy-cloud-container.md)。本檔的其他規則（順序、只往前、備份、seed）同樣適用。

## 基本資料與 seed

- **正式環境的基本資料（程式一定要有的初始資料）一律用 migration 管理**，包含新增、修改與停用。
- seed 只給 `local` 與測試用，不在 `dev` 以上的環境執行，也不在應用容器啟動時自動執行。
- 理由：只有一條路徑，既有資料庫與全新資料庫行為一致，不需要判斷「這個資料庫是不是全新的」，也不會出現「只改了 seed，既有資料沒變」的情況。
