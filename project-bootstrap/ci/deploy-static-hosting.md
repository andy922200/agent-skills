# 靜態託管：CI 部署

用途：前端用靜態託管時，CI 如何取得部署權限、保存建置產物、部署、驗證與回滾。靜態託管本身的規則（服務條件、快取、`config.json` 產生）見 [../docker/static-hosting.md](../docker/static-hosting.md)。
相關：[index.md](./index.md)、[pipeline.md](./pipeline.md)、[environments.md](./environments.md)、[../docker/static-hosting.md](../docker/static-hosting.md)。

## 前提

使用者已選定前端用靜態託管與所用的服務（見 [SKILL.md](../SKILL.md) 必問決策）。上傳指令與各服務的操作查該服務的最新文件，不憑記憶寫。

## CI 取得部署權限

- 部署用的權杖放 CI 平台的機密，**依環境分開**，權限只給部署該環境站點所需，不使用帳號層級的全權限金鑰。
- 服務支援短期憑證時優先使用，不把長期金鑰存在 CI 的機密。各服務支援度不同，查最新文件確認。
- 機密不貼在對話中，不寫進 workflow 檔。

## 建置產物的保存

因為各環境部署的是同一份產物、不重新 build（見 [pipeline.md](./pipeline.md)），產物要在建置後保存起來，供後續各環境的部署與回滾使用。

- 預設存在 CI 平台的產物儲存，以 git commit 識別；也可以存在使用者自己的儲存空間。
- **保留期限必須詢問使用者**：依「最多要能回滾到多久以前」決定，不設預設值。CI 平台的產物有保留期限，過期就不能回滾到那一版，要把這點告知使用者。
- 這裡用**保留期限**而不是單台主機與雲端容器的「保留版本數」，因為產物存在 CI 平台，由平台依期限自動清除；映像則是用版本數控制主機或 registry 上留幾版。兩者的目的相同：決定能回滾到多久以前的版本。

## 部署步驟

1. 取得該 commit 對應的建置產物。
2. 產生 `config.json`：讀取 CI 平台該環境的變數，並檢查欄位與 `config.example.json` 一致，見 [../docker/static-hosting.md](../docker/static-hosting.md)。設定值放哪裡見 [environments.md](./environments.md)。
3. 上傳建置產物與 `config.json` 到該環境的站點。
4. 驗證：用實際網域取得 `config.json` 確認欄位正確，並確認首頁能載入。失敗則這次部署失敗，後面的環境不會部署。

`production` 的部署需要人工核准，見 [environments.md](./environments.md)。

## 回滾

重新部署**舊 commit 的建置產物**，不重新 build。沒有自動回滾，與單台主機一致，見 [deploy-single-host.md](./deploy-single-host.md)。舊產物已超過保留期限時，無法回滾到該版，需要告知使用者。

## 驗證

沒有用實際網域驗證時，不寫「可對外存取」，如實說明未驗證。workflow 本身要推到 CI 平台才會實際執行，未推送前如實說明未驗證。
