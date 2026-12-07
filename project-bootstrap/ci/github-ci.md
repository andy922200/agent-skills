# GitHub 專屬設定

用途：CI 平台為 GitHub 時，補充 [index.md](./index.md) 各檔所需的平台專屬寫法。流程與規則以平台無關的檔案為準，本檔不複述。
相關：[index.md](./index.md)、[pipeline.md](./pipeline.md)、[deploy-single-host.md](./deploy-single-host.md)、[migration.md](./migration.md)、[environments.md](./environments.md)。

## 通用原則

- `permissions`：在 workflow 最上層先設成唯讀，需要寫入的 job（例如推送映像）再個別提高，只給該 job 需要的權限。
- `concurrency`：取消同一分支上已過時的執行。**migration 與部署例外**：同一環境同一時間只有一個在執行，且不取消進行中的，見 [migration.md](./migration.md)。檢查與部署放在同一個 workflow 時，workflow 層級的取消只套用在 PR，否則主分支的新推送會中斷進行中的部署。
- 啟用相依快取，快取鍵以 lockfile 為準。
- 每個 job 設定 `timeout-minutes`，避免卡住的 job 長時間佔用 runner 與額度。逾時時間依 job 而定，本檔不寫死數字；migration 的逾時依 [migration.md](./migration.md) 向使用者確認。

## 檢查把關與路徑過濾

以下依 GitHub 的 workflow 文件，實作時仍查最新文件確認。

- 檢查、建置推送與部署放在同一個 workflow，用 `needs` 串接。
- **必要檢查所在的 workflow 不用 `on.<事件>.paths` 過濾。** 整個 workflow 因此被跳過時，必要檢查停在 Pending，PR 無法合併。monorepo 改用一個偵測變更的 job，再以各 job 的 `if` 決定是否執行。
- 被 `if` 跳過的 job 回報成功；偵測 job 失敗時，依賴它的檢查 job 也會被跳過，等於沒檢查就通過。所以加一個彙整 job：`needs` 列出偵測 job 與所有必要的檢查 job，`if: ${{ always() }}`，任一結果是 `failure` 或 `cancelled` 就讓它失敗。合併保護只要求這個彙整 job。
- `needs` 鏈上游有 job 被跳過時，下游預設也跳過。彙整 job 之後的建置與部署 job，每一個都要在 `if` 用 `!cancelled()` 並明確判斷直接依賴的 job 結果為 `success`，否則只改單一端時可能不建置、不部署。

## 不可信的輸入與 fork 的 PR

以下依 GitHub 的安全說明，實作時仍查最新文件確認。

**不要把不可信的輸入直接嵌進 `run` 指令。** 由外部決定的值（PR 標題、分支名稱、issue 內文、提交訊息等）若直接寫在 `run` 的 `${{ }}` 內，會在 shell 執行前被展開，攻擊者可以把值寫成含指令的字串，在 runner 上執行。做法是先放進環境變數，再在腳本中讀取該環境變數。

**小心 `pull_request_target`。** 它在基底儲存庫的環境執行，帶著機密與權杖。若在其中 checkout 來自 fork 的 PR 程式碼並執行（例如測試指令、建置腳本），攻擊者就能用自己的程式碼取得機密。

- 預設不使用 `pull_request_target`。
- 必須使用時，**不 checkout 也不執行 PR 的程式碼**。
- 來自 fork 的 PR 不接觸部署與映像推送的機密。

## 版本固定

**action**：依信任程度分開處理。

| 來源 | 固定方式 |
|---|---|
| GitHub 官方，以及已驗證作者的 action | 主版本標籤 |
| 其他第三方 action | **完整 commit SHA**，同一行加註解標明對應的版本標籤 |

- SHA 必須是完整的，不能用縮寫，且要確認來自 action 本身的儲存庫，不是 fork。
- 標籤可能被移動或刪除，所以只有信任作者時才用標籤。CI 會接觸映像推送的憑證與部署用的 SSH 金鑰，第三方 action 被改動就可能取得這些機密，所以其他第三方一律用 SHA。
- 固定到 SHA 不會自動收到更新，包括安全修正。**建議啟用 Dependabot**，它同時能更新標籤與 SHA，並會更新同一行的版本註解。啟用是使用者在儲存庫的操作，skill 只提醒，不代為設定；不啟用時要告知使用者，並說明需要自己定期更新。
- 「誰算可信」由使用者決定，skill 不替他判斷；不確定時當作第三方，用 SHA。

**CI 中下載的工具**（不是 action，Dependabot 管不到）：

- 固定版本，不使用 `latest`。
- 下載後**驗證雜湊值**再使用，不下載後不驗證就執行。
- 版本號與雜湊值寫在同一處，更新時一起改。
- 實際的下載位置與驗證方式查該工具的最新文件，不憑記憶寫。

## 機密與變數的存放

- 機密只透過 `secrets` 傳入，不印在日誌，不寫進 workflow 檔。
- 機密放 `secrets`，非機密放變數（`vars`）。
- 各環境有各自的主機、金鑰與設定值時，依環境分開存放，不共用同一組。GitHub 以環境（Environments）區分，各環境功能的可用範圍依方案而定，實作時查最新文件。
- 單台主機部署需要哪些參數，見 [deploy-single-host.md](./deploy-single-host.md)。
- 靜態託管前端的設定值（見 [environments.md](./environments.md)）放各環境的變數（`vars`），部署步驟讀取後產生 `config.json`。

## 主分支保護

在儲存庫設定主分支的保護規則，要求 PR 的 CI 檢查通過才可合併；有彙整 job 時要求它即可（原則見 [pipeline.md](./pipeline.md)「通用原則」）。設定是使用者在儲存庫的操作，skill 只提醒，不代為設定。該功能在私有儲存庫是否可用依方案而定，實作時查最新文件確認，不假定；不可用時要告知使用者。

## `production` 人工核准

在 `production` 環境設定必要的審核者，部署 job 要綁定該環境，執行前會等審核者核准。該功能對私有 repo 是否可用依方案而定，實作時查最新文件確認，不假定。
