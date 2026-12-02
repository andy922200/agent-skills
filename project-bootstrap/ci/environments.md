# 各環境的設定值與核准

用途：決定各環境的設定值放哪裡，以及 `production` 部署是否需要人工核准。
相關：[index.md](./index.md)、[pipeline.md](./pipeline.md)、[docker/single-host-compose.md](../docker/single-host-compose.md)、[docker/static-hosting.md](../docker/static-hosting.md)、[deploy-static-hosting.md](./deploy-static-hosting.md)。

## 各環境的設定值放哪裡

設定值最後要到哪裡，決定正本放哪裡：

| 情況 | 設定值最後到哪裡 | 正本 |
|---|---|---|
| 後端在單台主機，前端也是容器 | 主機上各環境的設定檔 | **主機上的設定檔**，repo 只放範例檔，見 [docker/single-host-compose.md](../docker/single-host-compose.md) |
| 前端用靜態託管 | CI 在部署步驟中產生 `config.json` 並上傳 | **CI 平台的環境變數**，依環境分開，不放進 repo |

- 靜態託管的前端設定值（例如 API 位址）是「各環境的差異」，不是程式的一部分，放在 CI 平台的環境變數，由部署步驟讀取後產生 `config.json`，與「同一份建置產物，只換設定」的原則一致。
- 這些值都是可公開的設定。機密一律走 CI 平台的機密機制，不放進前端的設定，也不在此討論。
- 本檔只寫「放在 CI 平台的環境變數」，不寫死某個平台。各平台的設定位置與語法見平台檔，GitHub 見 [github-ci.md](./github-ci.md)。

## `production` 人工核准

**`production` 部署要人工核准**，由指定的人確認後才開始執行。這是「前一層環境已驗證通過」的確認關卡，對應 [pipeline.md](./pipeline.md)「同一份映像升級環境」的第 3 步。

- 核准的設定方式依 CI 平台，GitHub 見 [github-ci.md](./github-ci.md)；該功能是否可用依平台與方案而定，實作時查最新文件確認，不假定。
- 只有一個環境的專案沒有「前一層」，核准的意義較小，是否仍要求由使用者決定。
- 核准是對**部署**把關，不取代 CI 的測試。
