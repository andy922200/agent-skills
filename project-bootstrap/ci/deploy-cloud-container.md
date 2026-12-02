# 雲端容器服務：CI 部署

用途：後端部署目標為雲端容器服務（平台代管的容器）時，CI 如何取得權限、部署、執行 migration、清理映像與回滾。本檔**與平台無關**，只放各平台共通的原則；平台的指令與設定語法使用者選定後查最新文件，不憑記憶寫。服務本身的規則（無狀態、設定與密鑰、資料庫）見 [../docker/cloud-container.md](../docker/cloud-container.md)。
相關：[index.md](./index.md)、[pipeline.md](./pipeline.md)、[environments.md](./environments.md)、[migration.md](./migration.md)、[../docker/cloud-container.md](../docker/cloud-container.md)。

## 前提

使用者已選定雲端容器服務與平台（見 [SKILL.md](../SKILL.md) 必問決策、[../docker/cloud-container.md](../docker/cloud-container.md)「先問平台」）。環境之間的隔離程度見 [../docker/common.md](../docker/common.md)「環境之間的隔離」；環境各自獨立時，每個環境對應平台上**各自獨立的服務**（或獨立的專案、帳號），彼此不共用。

## CI 取得平台權限

- 平台支援**短期憑證**（例如 OIDC 聯合身分）時使用，不把長期金鑰存在 CI 的機密。**動手前問使用者平台是否支援**，不假定。
- 不支援時，長期金鑰放 CI 平台的機密，**依環境分開**，權限只給「更新該環境的服務與執行一次性工作」所需，不使用帳號層級的全權限金鑰。
- 機密不貼在對話中，不寫進 workflow 檔。

## 用什麼指定映像

部署時以 **digest** 指定映像，因為 tag 可以被覆蓋，digest 不行。平台通常在推送後就能取得 digest，由建置步驟傳給部署步驟。原則與單台主機一致：不用 `latest`，部署的就是建置出來的那一份，升級各環境不重新 build（見 [pipeline.md](./pipeline.md)）。

## 部署步驟

1. 取得這次要部署的映像 digest。
2. 套用資料庫 migration（專案使用 migration 工具時），見下節。
3. 更新該環境的服務，改用新映像。
4. 等平台回報部署完成。平台通常是滾動更新，通過健康檢查才會切流量，健康檢查端點見 [../docker/cloud-container.md](../docker/cloud-container.md)。
5. 以實際網域呼叫健康檢查端點驗證，並設定重試次數與間隔；全部失敗則這次部署失敗，後面的環境不會部署。
6. 清理舊映像。

與單台主機的差異在第 3、4 步：服務更新與健康檢查由平台負責，CI 只負責觸發並等結果。`production` 的部署需要人工核准，見 [environments.md](./environments.md)。

## migration 在哪裡跑

託管資料庫通常在私有網路內，CI 的執行環境連不到，所以 migration 在**平台上**以一次性工作執行：

- 用這次要部署的新映像執行一次性工作，只跑 migration。CI 觸發並等待結果，**成功才更新服務**，失敗就中止，舊版不受影響。
- 其他規則（只往前、不用 down、套用前備份、基本資料與 seed、避免同時 migrate）沿用 [migration.md](./migration.md)，不另寫一套。
- **平台不支援一次性工作時**，不自行假定替代做法，告知使用者並請他選，因為替代做法（例如另設能連到資料庫的跳板）牽涉網路與安全設定。
- 逾時：向使用者詢問單次 migration 預期最久多久，見 [migration.md](./migration.md)。
- 備份：託管資料庫通常有快照功能，但是否可用、多久一次依平台而定，動手前確認。沒有備份機制時，依 [migration.md](./migration.md) 告知使用者並停止。

## 舊映像清理

- 在 registry 端用保留規則處理（registry 支援時），保留數量沿用 [deploy-single-host.md](./deploy-single-host.md)「舊映像保留」，不另訂。
- **不刪除仍被服務引用的映像**，且只清本專案的映像。
- registry 不支援保留規則時，告知使用者，不自行寫刪除腳本。

## 回滾

重新部署舊 commit 的映像（用當時的 digest），走與正常部署相同的流程，不重新 build。回滾前要確認資料庫 migration 與舊版程式相容，見 [migration.md](./migration.md)「向後相容」。

- CI 不做自動回滾，與單台主機一致，見 [deploy-single-host.md](./deploy-single-host.md)。
- **有些平台自己會在新版健康檢查失敗時退回舊版**，由平台決定、各平台不同，skill 不假定有或沒有。但 CI 的部署結果仍要標示失敗（因為新版沒有上線），不能因為平台自己退回舊版就當成功。

## 驗證

平台上的部署需要使用者的帳號與環境才能驗證。沒有這些時，如實說明未驗證，不寫成通過；沒有用實際網域驗證時，不寫「可對外存取」。
