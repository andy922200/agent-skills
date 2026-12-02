# 前端提供方式：靜態託管

用途：使用者選定前端用靜態託管（不使用前端容器）時，補充這個做法的規則。後端與相依服務的部署目標是另一個決定，見 [common.md](./common.md)。CI 的部署步驟與憑證見 [../ci/deploy-static-hosting.md](../ci/deploy-static-hosting.md)。
相關：[common.md](./common.md)（通用原則與部署目標、前端提供方式的選擇）、[SKILL.md](../SKILL.md)、[frontend/common.md](../frontend/common.md)、[ci/index.md](../ci/index.md)。

## 前提

先讀 [common.md](./common.md)，確認使用者已明確選擇「前端用靜態託管」。後端的容器化與部署目標仍適用 common 的通用原則與所選的部署目標檔。

## 與前端容器的差異

- 前端不使用容器，所以 [common.md](./common.md)「前端容器：啟動時產生 config.json」**不適用**。前端環境設定仍採啟動時注入的原則（見 [frontend/common.md](../frontend/common.md)），但 `config.json` 改在**部署步驟**依各環境產生並一併上傳。
- 前端只 build 一次的原則不變：各環境使用同一份建置產物，只換 `config.json`。
- 前端與 API 網域不同，後端的 CORS 白名單要包含靜態託管的網域，依環境各設一組（見 [backend/common.md](../backend/common.md)）。

## 先問：用哪個靜態託管服務

**必問，不設預設，也不在 skill 中寫死任何供應商。** 使用者選定後，上傳方式與驗證步驟查該服務的最新文件。選用的服務至少要能做到：

- 每個環境能各自獨立部署（獨立的站點或專案、獨立的網域）。
- 能設定 SPA 的 fallback：前端用 history 模式的路由時，直接開啟 `/some/page` 要回傳 `index.html`，否則重新整理會是 404。
- 能設定個別檔案的快取標頭（見下節）。
- CI 能用權杖或短期憑證自動部署，不需要人工操作。

使用者選的服務做不到其中任何一項時，告知使用者影響，由使用者決定是否繼續，不自行略過。

## 快取：`config.json` 與 `index.html` 不能被長期快取

`config.json` 若被快取，改了 API 位址卻還讀到舊的設定。

| 檔案 | 快取做法 |
|---|---|
| 檔名含雜湊的資源（前端建置工具預設會產生） | 可以長期快取 |
| `index.html`、`config.json` | 不快取，或每次向伺服器確認是否過期 |

服務是否能個別設定快取標頭依平台而定，實作時查最新文件。不能設定時，告知使用者可能看到舊設定的風險，不假定沒問題。

## 部署時產生 `config.json`

建置產物不含環境設定（見 [ci/pipeline.md](../ci/pipeline.md)），部署步驟才加進去：

1. 取得與升級各環境相同的那一份建置產物。
2. 讀取 CI 平台該環境的變數，產生 `config.json`。做法與前端容器相同：用 `jq`，值一律是字串，見 [common.md](./common.md)。
3. 檢查必要欄位都存在，且欄位與 `config.example.json` 一致，才繼續。
4. 把 `config.json` 與建置產物一起上傳。

`config.json` 只放可公開的設定，機密不進前端（見 [ci/environments.md](../ci/environments.md)）。完整的 CI 步驟、憑證、回滾見 [../ci/deploy-static-hosting.md](../ci/deploy-static-hosting.md)。

## 驗證

- 用實際網域取得 `config.json`，確認欄位正確，並確認首頁能載入。
- 直接開啟非首頁的路由並重新整理，確認 SPA fallback 有效。
- 沒有用實際網域驗證時，不寫「可對外存取」，如實說明未驗證。
