# 玩家外觀與角色資產架構提案 V1

## 範圍與現況

此文件定義個人外觀、固定職業造型、武器槽與 Godot 合成方式。這次整理只加入規格、選項 ID 清單和資料範例，不產生角色圖、不匯入正式場景，也不改玩家控制程式。

PLAYER001 現有正面 Idle 圖為 362×724 px 的劍＋盾牌合成圖；六張圖及相關 PXO 專案都沒有可取用的本體/武器獨立圖層。既有 64 px Walk 候選不符合單手劍主手規格。這些素材僅作參考與預覽。

## 資料責任

玩家存檔保留以下 ID：`gender`、`hairstyle_id`、`hair_color_id`、`skin_tone_id`、`eye_style_id`、`eye_color_id`、`class_id`、`advancement_tier`、`main_weapon_id`、`offhand_weapon_id`。欄位型別和必填規則見 `data/player_appearance.schema.json`；選項 ID 與職業裝備白名單見 `assets/characters/player/catalogs/appearance_options_v1.json`。

個人外觀 ID 與職業進度分開處理：轉職只改 `class_id` / `advancement_tier` 對應的職業造型；換裝只改武器 ID。不得重設五項個人外觀。每次讀檔以 ID 查目錄；未知 ID 應回報資料錯誤並保留原值，不要靜默覆蓋存檔。

## 素材路徑提案

```text
assets/characters/player/
├── catalogs/appearance_options_v1.json
├── head/
│   ├── face/{gender}/{skin_tone_id}/face.png
│   ├── eyes/styles/{eye_style_id}.png
│   ├── eyes/palettes/{eye_color_id}.tres
│   ├── hair/styles/{hairstyle_id}/back.png
│   ├── hair/styles/{hairstyle_id}/front.png
│   └── hair/palettes/{hair_color_id}.tres
├── body/{gender}/{class_id}/tier_{tier}/{offhand_family}/
│   ├── body_idle_front_64x64_v01.png
│   └── body_walk_front_4f_64x64_v01.png
├── weapons/{class_id}/main_hand/{main_weapon_id}/
├── weapons/{class_id}/off_hand/{offhand_weapon_id}/
├── effects/{class_id}/
└── characters/PLAYER001/   # 原始參考、合成預覽與來源，不搬移、不冒充分層素材
```

髮型影格分前髮/後髮；髮型輪廓和髮色調色板分開，避免建立 8×8 組合圖。膚色使用臉部膚色材質/遮罩，眼型和眼色也分開。上述調色板路徑是規劃，實際 Godot 色盤資源格式待小樣本驗證。

Body 依性別、職業、轉職階段和副手類型解析。副手類型可選擇對應不同服裝/護具造型；如某個階段兩種副手共用身體，catalog 可將兩個鍵映射到同一 body set，避免重複素材。主手和副手本身永遠獨立。

## Godot 合成方式

以 `CharacterVisual` 作為純視覺根節點，不接管移動、尋路、碰撞或輸入。所有可疊圖層使用相同 64×64 影格與固定 pivot；使用一份角色動畫時間/方向狀態，同步驅動各部件。建議子層：

```text
CharacterVisual
├── HeadBackHair
├── Body
├── HeadBase
├── Eyes
├── HeadFrontHair
├── MainHand
├── OffHand
└── Effects
```

Head 與 Body 共用 `feet_anchor`、`neck_anchor` 和 `head_anchor`。Face/neck skin layer 要覆蓋至衣領下方，Body 領口再遮住接縫；以相同皮膚 ID 和校準過的 1–2 px 重疊消除縫隙。髮尾可放在 Body 前或後的獨立髮層。匕首只載入 `OffHand`，不可合併進劍或 Body。武器遮擋順序可按四方向配置 z-order，不要為每種裝備重畫整身。

## 職業與轉職解析

- 劍士：主手 `one_handed_sword`；副手只接受 `shield` 或 `dagger`。
- 法師：主手 `staff`；副手只接受 `magic_book` 或 `talisman`。
- `class_id`、`advancement_tier`、`gender` 和副手類型映射至固定 `body_set_id`。
- `main_weapon_id` / `offhand_weapon_id` 必須通過 class catalog 白名單；錯誤組合不得顯示成跨職業武器。
- 未來轉職只新增 tier/body mappings；個人外觀欄位保持原值。

## PLAYER001 第一階段製作順序

1. 保留六張 PNG、PXO 和目前預覽；將它們只用作外觀參考。
2. 先完成一張正面 Idle 頭身接合概念樣本：Body + Head 子層 + 單手劍 + 盾牌。以程式檢查畫布、錨點、透明度和合成結果。
3. 對照樣本製作同一姿勢的匕首副手，驗證只替換 OffHand，不改 Body/Head。
4. 對一組髮型、髮色、膚色、眼型、眼色做資料驅動替換測試。
5. 頭身和裝備切換通過後，再將正面六張參考變體轉成可用的動畫素材；它們目前不是正式連續動畫。
6. 最後才擴充 PLAYER001 其他方向和 Walk。

## 素材缺口與限制

目前缺少可獨立組合的頭部/頭髮/臉部/眼睛、男性劍士 Body、單手劍、盾牌和匕首圖層。AI 圖像編修可嘗試從合成參考推導 Body-only 及獨立裝備，但被遮蔽像素只能補畫，不能無損還原；候選需經自動尺寸/錨點/透明檢查及預覽驗收。這份規劃沒有呼叫 AI 或付費 API。

## 粗略工作量

- 低風險資料架構：已完成（Schema、ID catalog、PLAYER001 範例）。
- 正面 Idle 單一樣本與頭身/武器合成驗證：預估 2–4 小時，含 AI 候選重試和程式檢查。
- 頭部選項批次、小樣本品質整理和 Godot 獨立組合預覽：再估 3–6 小時。
- 四方向 Idle/Walk、所有轉職 Body set 及完整選項素材：超出第一階段；素材數量需先以樣本確定後再估。
