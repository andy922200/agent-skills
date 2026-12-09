---
name: security-standards
description: >-
  開發或盤點會處理外部輸入、帳號、密鑰、資料庫或正式環境的功能時使用，提供注入、XSS、登入與授權、濫用防護、相依套件、環境隔離與 AI agent 權限界線的規則。常見觸發句式：「資安檢查」、「安全性盤點」、「上線前資安」、「加登入」、「權限檢查」、「做檔案上傳」、「接 webhook」、「SQL injection」、「XSS」、「CSRF」、「處理密鑰」、「密鑰外洩」、「連正式資料庫」、「查正式環境資料」。SKIP：純靜態畫面與樣式、併發與重複送出（用 fullstack-failure-check）、修已回報的一般 bug（用 reproduce-then-fix）、攻擊測試他人或運行中的系統。規範：外部輸入一律不信任；盤點時只回報、使用者選定後才改；連正式環境要逐次取得許可。
---

# security-standards

## 何時使用

- 開發中：新增或修改接收外部輸入的端點與頁面、登入與權限、檔案上傳、對外抓取、webhook、資料庫查詢、密鑰與環境設定、相依套件。
- 盤點既有程式：唯讀找出上述地方的缺口。
- 要碰密鑰或正式環境之前。

**不適用**：純靜態畫面與樣式；併發與重複送出用 `fullstack-failure-check`；已回報的一般 bug 用 `reproduce-then-fix`。

## 紅線

任何情況都適用，不因趕時間或「只是內部工具」放寬。

- 來自外部的值一律不信任：請求的每個部分、上傳的檔案、第三方回應、模型輸出、資料庫中原本由使用者寫入的值。
- 防線在後端。前端的檢查只改善體驗，擋不住任何東西。
- 密鑰不進 repo、映像、日誌、前端與對話。
- 不為了讓功能通過而關掉或放寬安全設定（例如憑證驗證、來源限制、權限檢查）。確實需要時停下來，說明後果並由使用者決定。
- AI agent 不讀密鑰值、不自行連正式環境，見 [agent-access.md](./agent-access.md)。

## 動手前先讀

| 要做的事 | 先讀 |
|---|---|
| 碰密鑰、正式環境、執行不熟悉的指令 | [agent-access.md](./agent-access.md) |
| 環境設定、密鑰管理、密鑰外洩、開發者電腦 | [environment.md](./environment.md) |
| 把外部值帶進查詢、指令、路徑、樣板 | [injection.md](./injection.md) |
| 資料庫帳號、連線、敏感資料、備份、測試要寫入使用者資料 | [database.md](./database.md) |
| 顯示外部內容、轉址、安全標頭 | [web.md](./web.md) |
| 登入、session 與權杖、授權檢查 | [auth.md](./auth.md) |
| 公開端點、會花錢的操作、上傳、抓外部網址、webhook | [abuse.md](./abuse.md) |
| 新增或更新套件、漏洞與密鑰掃描 | [dependencies.md](./dependencies.md) |

## 兩種用法

- **開發中**：動手前讀對應主題檔，答案反映在實作與測試上；回報時列出考慮過但沒處理的。
- **盤點既有程式**：全程唯讀，回報位置、可被怎麼利用、後果與建議做法。使用者選定後才改，修的流程依 `reproduce-then-fix`。

## 驗證的界線

- 只在本機或拋棄式環境重現，使用假資料。
- 不對運行中的環境或他人的系統做攻擊測試。
- 重現用的輸入以能證明問題為限，不做會刪改資料或耗盡資源的版本。

## 依後果排序

| 順序 | 後果 |
|---|---|
| 1 | 資料外洩或被竄改、越權操作、密鑰外洩、遠端執行 |
| 2 | 服務癱瘓、費用暴增、帳號被大量嘗試 |
| 3 | 縱深防禦缺口（單獨無法利用，但少一層保護） |

結果依上表排序交給使用者決定；決定不處理的記下原因。第 1 類即使使用者沒問到，看到就要提出。

## 回報

- 檢查了哪些地方、哪些沒檢查。沒檢查的不得寫成安全。
- 每項：位置、利用方式、後果、分清「讀程式推斷」或「已重現」、建議做法。
- 回報內容不貼出密鑰值與個資。
- 本 skill 的檢查不等於完整的資安稽核或滲透測試，專案有合規要求時要讓使用者知道這一點。

## 其他正本

以下已寫在別處，本 skill 不複述。對應的 skill 沒安裝時，告知使用者這幾項沒有涵蓋。

| 內容 | 正本 |
|---|---|
| CORS 白名單、日誌不得記錄的內容、錯誤回應不洩漏內部資訊 | [project-bootstrap/backend/common.md](../project-bootstrap/backend/common.md) |
| 容器非 root、`.dockerignore`、環境之間的隔離層級 | [project-bootstrap/docker/common.md](../project-bootstrap/docker/common.md) |
| GitHub Actions 的指令注入、第三方 action 版本固定 | [project-bootstrap/ci/github-ci.md](../project-bootstrap/ci/github-ci.md) |
| 併發、重複送出、做到一半失敗 | [fullstack-failure-check](../fullstack-failure-check/SKILL.md) |
| 備份與還原演練 | [project-bootstrap/docker/common.md](../project-bootstrap/docker/common.md) |

## 完成前檢查

- [ ] 讀過對應的主題檔
- [ ] 每個外部輸入的去處都確認過
- [ ] 授權檢查在後端，且用「別人的帳號」測過或如實說明沒有
- [ ] 沒有密鑰值進到 repo、日誌、前端或對話
- [ ] 沒有放寬任何安全設定，或已取得使用者同意並記錄原因
- [ ] 沒檢查的部分已列出
