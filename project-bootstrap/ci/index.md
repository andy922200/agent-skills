# CI 起手（入口）

用途：建立（新專案）或導入（既有專案）CI、映像建置與部署流程時，先讀本檔，再依要做的事讀對應的檔案。本資料夾把「平台無關的流程」與「各 CI 平台專屬的設定」分開。
既有專案：先讀 [start-flow/existing-project.md](../start-flow/existing-project.md)。本檔的「先問」「動手前必須先詢問」在現況已能推出答案時，改為請使用者確認，不重複詢問。
相關：[SKILL.md](../SKILL.md)、[frontend/common.md](../frontend/common.md)、[backend/common.md](../backend/common.md)、[docker/common.md](../docker/common.md)。

## 前提

- 先確認必問決策：後端部署目標、前端提供方式、映像 registry、遠端與 CI 平台、失敗通知（見 [SKILL.md](../SKILL.md)）。
- 流程中執行的 lint、格式檢查、型別檢查、測試、build 指令，以專案實際指令為準（`package.json` 或對應技術線的設定），不在此重複記錄。

## 動手前先讀

先判斷這次要做的事，讀對應檔案；跨領域任務讀多份。

| 要做的事 | 先讀 |
|---|---|
| 流程總覽：要有哪些流程、同一份映像如何逐層升級環境 | [pipeline.md](./pipeline.md) |
| 各環境的設定值放哪裡、`production` 是否人工核准 | [environments.md](./environments.md) |
| 單台主機：CI 如何連線、如何部署與回滾 | [deploy-single-host.md](./deploy-single-host.md) |
| 雲端容器服務：CI 如何取得權限、部署、跑 migration、清理與回滾 | [deploy-cloud-container.md](./deploy-cloud-container.md) |
| 前端用靜態託管：CI 如何取得權限、保存產物、部署與回滾 | [deploy-static-hosting.md](./deploy-static-hosting.md) |
| 資料庫 migration 的部署順序與規則 | [migration.md](./migration.md) |
| 使用 GitHub 時的平台專屬設定 | [github-ci.md](./github-ci.md) |

## CI 平台

CI 平台是必問決策（見 [SKILL.md](../SKILL.md)），**不設預設，沒回答前不得開始 CI 相關工作**。

| 平台 | 專屬設定 |
|---|---|
| GitHub | [github-ci.md](./github-ci.md) |
| 其他（例如 GitLab） | 目前沒有對應文件。流程與規則仍適用，平台語法請使用者提供，不憑記憶假定 |

### 新增平台檔的規則

新增其他平台時，在本資料夾新增 `<平台>-ci.md`，並在上表與 [SKILL.md](../SKILL.md) 補連結。平台檔只放該平台的語法與慣例（權限、並行控制、快取、機密與變數的存放、版本固定），不複述平台無關的流程。

## 版本號

CI 平台的 action、runner 映像與工具的版本號會變動，不寫進本資料夾。建立流程時，查當下最新穩定版再填入。

## 驗證

- 能在本機驗證的部分（指令、Dockerfile）先跑過。
- 流程本身要推到 CI 平台才會實際執行；未推送前如實說明未驗證，不寫成通過。
