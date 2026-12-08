# 新專案起手流程

用途：從零建立新專案時的流程。專案已存在時改走 [existing-project.md](./existing-project.md)。必問決策表在 [SKILL.md](../SKILL.md)，各領域的規則在 [frontend/common.md](../frontend/common.md)、[backend/common.md](../backend/common.md)、[docker/common.md](../docker/common.md)、[ci/index.md](../ci/index.md)。
相關：[SKILL.md](../SKILL.md)、[existing-project.md](./existing-project.md)。

1. 讀規格，列出尚未決定的必問決策。**分階段詢問**：
   - **開工前**問會影響整個專案結構的項目：專案型態、環境層級、前端技術線、後端技術線、資料庫。規格已寫明的直接採用。
   - **其餘在處理到該領域時才問**：
     - 前端：前端錯誤收集。
     - 後端：後端錯誤追蹤。
     - Docker 部署：後端部署目標、環境之間的隔離、前端提供方式、對外接入方式（單台主機時）。
     - CI：遠端與 CI 平台、映像 registry、失敗通知。
   - 只有特定情境才會問到的決策，見 [SKILL.md](../SKILL.md) 必問決策表之後的說明。
2. 文件起手：依 `agents-md-authoring` 寫 `README.md` 與 `AGENTS.md`。
   - 只寫已確定的事：概述、硬性禁令、協作約定、規格連結。
   - 還不存在的路徑、指令、版本先不寫，避免文件一開始就是錯的。
   - 規格是需求正本，只連結不複述。README 管人類上手，`AGENTS.md` 管 AI 規則。
   - 協作約定中寫明「修復壞掉的東西時依 `reproduce-then-fix`」，只指名不複述。該 skill 沒安裝時告知使用者。
   - 協作約定中寫明「寫入資料、非同步載入或快取的功能依 `fullstack-failure-check` 檢查失敗情境」，只指名不複述。該 skill 沒安裝時告知使用者。
3. 建立專案骨架與目錄。
4. 依 [SKILL.md](../SKILL.md)「動手前先讀」表讀對應檔案，按下列順序處理領域：
   - **前端與後端可並行**，彼此沒有硬性先後，使用者可以指定先做哪個。
   - **Docker 與 CI 在前後端都能在本機跑起來之後才做**：它們是包裝已能運作的東西，應用還跑不起來就寫部署，驗證不了。Docker 先於 CI。
   - 同一個領域內一次處理一件事。
5. 每新增一個指令、目錄或設定檔，當下同步 README／`AGENTS.md`，不留到最後。
6. 驗證：文件裡寫的指令都實際跑過。
7. 建置完成後交給 `agent-docs-audit` 做收尾查核。
