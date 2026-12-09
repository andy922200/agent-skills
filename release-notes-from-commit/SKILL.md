---
name: release-notes-from-commit
description: >-
  依 Git 歷史撰寫 Release notes 時使用，支援三種輸入：單一指定 commit、commit 範圍（<from>..<to>，tag 或 SHA）、尚無前一版時的首次發版。適用於使用者提供 commit SHA、tag 範圍，或要求撰寫首版版本說明；不適用於挑選多個不連續 commits 或依 PR 清單產生 changelog。開始前必須先確認撰寫語言與模式；單一 commit 須範圍單一、可獨立 cherry-pick，範圍與首版須先經使用者確認收錄範圍。
---

# release-notes-from-commit

## 共同前置條件

依下列順序執行，完成前不得開始撰寫 Release notes：

1. 先確認使用者要使用的語言。若同一個請求已明確指定語言，直接採用；否則先詢問，不得從 repository 文件語言、使用者介面或 commit message 自行推定。
2. 依使用者提供的資訊判定模式。無法判定時先詢問，不得自行挑選起訖點。

   | 模式 | 輸入 | 接著看 |
   |---|---|---|
   | 單一 commit | 一個 commit reference | 〈單一 commit 模式〉 |
   | 範圍 | 起點與終點（`<from>..<to>`，tag 或 SHA） | 〈範圍模式〉 |
   | 首版 | 只有終點（`HEAD`、tag 或 SHA），且沒有前一版 | 〈首版模式〉 |

3. 將所有 reference 解析成完整 SHA。以 Git 歷史內容為事實來源，不得用目前工作區內容代替。

挑選多個不連續的 commits，或依 PR 清單整理，不在本 Skill 範圍內；告知使用者，不要自行改用範圍模式湊出結果。

## 單一 commit 模式

確認該 commit 是範圍單一、語意完整，可作為獨立 cherry-pick 與發布說明的單位。以其父提交為基準檢查 metadata、檔案清單與完整 diff：

```bash
git show --no-ext-diff --format=fuller --stat <commit>
git diff --no-ext-diff --find-renames <commit>^ <commit>
```

只有同時符合下列條件，才可直接產生 Release notes：

- 是具有單一父提交的普通 commit，不是 merge commit。
- 所有變更共同服務一個可明確描述的目的，沒有混入無關功能、重構、文件或資料修改。
- commit 本身包含完成該目的所需的實作與必要契約變更，沒有明顯依賴未包含或未指出的前置提交。
- 可以只根據 commit 內可觀察到的事實完整描述，不需要猜測發布範圍或自行挑選部分變更。

Git 能執行 `cherry-pick` 不代表該變更可獨立發布；仍須判斷它在語意上是否完整且範圍單一。

若任一條件不成立或無法確認，停止產生 Notes，指出具體疑點並先詢問使用者目的。例如：

> 這個 commit 同時包含前端功能與資料契約變更，無法確認是否要視為同一個發布單位。你希望描述整個 commit、只整理其中一部分，還是先拆成可獨立 cherry-pick 的 commits？

在使用者回答前，不得自行排除檔案、改用相鄰 commits、拆 commit，或把混合變更包裝成單一版本目的。

## 範圍模式

範圍 `<from>..<to>` 不含 `<from>`、含 `<to>`。單一 commit 模式的四項條件不適用於此；混合多件事的 commit 拆成多個條目即可。

```bash
git merge-base --is-ancestor <from> <to>
git log --no-ext-diff --reverse --stat --format=fuller <from>..<to>
git diff --no-ext-diff --find-renames <from> <to>
```

- `<from>` 不是 `<to>` 的祖先時停止，告知使用者並確認起訖點。
- 逐一檢視範圍內每個非 merge commit 的 diff，不能只依 commit message 分類。merge commit 只用來辨識 PR 編號與脈絡，不另列條目；若它本身含衝突解決的改動，一併檢視。
- 以 `<from>` 到 `<to>` 的最終差異為準：範圍內加入後又 revert 或移除的改動不列。
- 同一版才加入的功能，其開發途中的修正併入該功能，不另列為「修正」。

## 首版模式

用於沒有任何前一版可比較的第一次發版。先確認：

```bash
git rev-parse --is-shallow-repository
git tag --merged <to>
```

- shallow clone 時停止，歷史不完整無法描述首版。
- `<to>` 之前已有版本 tag 時（指向 `<to>` 本身的 tag 不算），改問使用者是否使用範圍模式。

收錄從第一個 commit（含）到 `<to>` 的內容：

```bash
git log --no-ext-diff --reverse --format='%h %s' <to>
git ls-tree -r --name-only <to>
```

- 寫成**功能總覽**，描述 `<to>` 當下可用的能力，不逐 commit 列條目。
- 以 `<to>` 的程式內容為準，commit 歷史只用來找線索；每項能力都要在該版內容中確認存在。以 `git show <to>:<path>` 讀取。
- 不列「修正」與「破壞性變更」：沒有前一版可相對比較。已知限制或部署前置需求有證據才寫。

## 範圍確認（範圍與首版模式）

撰寫前先回報下列事項，等使用者確認：

- 模式、起訖點的完整 SHA，以及收錄的 commit 數。
- 預計不列入的改動與原因（已 revert、純內部改動等）。
- 疑點，例如半成品功能、看似依賴範圍外前置條件的改動。

## 分析與撰寫

依實際差異整理：

- 版本目的與使用者可感知的結果。
- 重要的新功能、修正或契約變更。
- 相容性、破壞性差異與必要遷移方式；沒有證據時省略，不得推測。
- 已由 commit 內容或使用者提供資訊證實的驗證結果；不得把未執行的測試寫成已通過。
- 來源完整 SHA；需要線上連結時，先確認 repository URL。

依使用者指定的語言撰寫。內容以版本影響為主，不逐檔複述 diff，也不加入 Git 歷史無法支持的動機、日期、issue、相容性承諾或效能結論。

- 內文只寫讀者需要知道的事，不寫發版作業的幕後說明，例如「版號為事後補標」。
- repository 公開時，尚未部署到線上的安全修正與線上仍存在的弱點不寫入內文；告知使用者省略了什麼。

### 範圍與首版模式的結構

**使用者導向為主**：章節依使用者感受到的影響劃分，不依前後端等領域分類。

- 範圍模式的章節：摘要、破壞性變更、新功能、改善、修正。破壞性變更需附遷移方式（有證據時）。
- 首版模式的章節：摘要、主要功能、部署與設定需求。
- 條目不加領域標籤。只有部署者必須動手才能正常升級的條目（例如新增環境變數、手動執行腳本），才在條目開頭加 `**需操作**：`（英文版用 `**Action required:**`），並寫明要做什麼。中文的冒號要放在 `**` 外面：`**需操作：**` 後面緊接中文字時，GitHub 不會把它渲染成粗體（2026-12 實測 v1.3.0）。
- 純內部改動（重構、測試、格式、文件、agent 設定）不列。CI 與部署的改動只在影響發版、部署或維運方式時列出，例如新增環境變數、調整映像檔或部署步驟。
- 範圍與首版模式的每個條目都在句末附來源，先編號、後短 SHA，各用一組半形括號：`(#12) (a1b2c3d)`。沒有 PR 或 Issue 編號時只寫 `(a1b2c3d)`；多個來源以逗號分隔：`(#2, #3) (a1b2c3d, e4f5a6b)`。附來源的條目句末不加句號。
- 首版模式的來源是實際引入該能力的 commit，需以 diff 或 `git log -G` 確認，不可只憑 commit message 推斷；文末另標示終點的完整 SHA。

```markdown
## 新功能

- <使用者可感知的結果> (#12) (a1b2c3d)
- **需操作**：<部署者要做的事與原因> (#13) (b2c3d4e)

## 修正

- <修正後的行為> (e4f5a6b)
```

### 多語言版本

使用者指定多種語言時，寫在同一份內文，依使用者列出的順序排列；各語言的條目、順序與來源完全一致。文末的來源 SHA 只放一次。

要發布到 GitHub Release 時，在開頭放跳到其他語言的連結。Release 頁的連結必須指向加了 `user-content-` 前綴的名稱，只寫 `#english-version` 點了不會捲動（2026-12 實測）：

```markdown
[English](#user-content-english-version)

<第一個語言的內容>

---

<a name="english-version"></a>

# English
```

## 輸出與權限邊界

若使用者沒有指定格式，輸出可直接貼入 GitHub Release 的 Markdown；依內容需要包含摘要、重要變更、相容性／破壞性差異與來源 commit 或範圍，沒有實質內容的段落不要硬加。

產生 Release notes 不代表已授權建立 tag、發布 GitHub Release、上傳附件、推送分支或修改 commit。只有使用者明確要求這些操作時才執行，並在操作前再次核對目標 repository、tag 與 commit。

發布前，把完整內文（含所有語言）給使用者看過並取得同意。tag 標在實際上線的 commit，無法從部署紀錄確認時先詢問使用者。

發布後逐項確認並回報：

- tag 指向預期的 commit，Release 不是草稿或 prerelease。
- 線上內文與核可的內容一致。
- PR／Issue 編號與短 SHA 已自動成為連結。
- 頁內跳轉連結在瀏覽器實際點擊會捲動到目標；剛編輯完可能讀到快取的舊內文。
