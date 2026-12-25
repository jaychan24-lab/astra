# PLAYER001 Sprite 與裝備素材命名規格 v1

## 共通規格

- 角色本體與每件裝備皆為獨立透明 PNG，不把武器烘焙進角色本體。
- 單格 64×64 px；方向列序固定 Down、Left、Right、Up。
- Idle：每方向 1 格，建議圖集 4 欄 × 1 列（256×64 px）。
- Walk：每方向 4 格，建議圖集 4 欄 × 4 列（256×256 px）。
- 角色本體與武器影格使用相同格尺寸、方向列、步態影格索引及腳底基準點。
- 使用真正透明背景；不含參考圖中的標題、格線、標籤、面板、底色或展示陰影。
- 版本號以 `_v01` 結尾；正式核可後遞增版本，不覆寫參考圖。

## 檔名

```text
PLAYER001_body_idle_4dir_64x64_v01.png
PLAYER001_body_walk_4dir_4f_64x64_v01.png
PLAYER001_main_sword_idle_4dir_64x64_v01.png
PLAYER001_main_sword_walk_4dir_4f_64x64_v01.png
PLAYER001_off_shield_idle_4dir_64x64_v01.png
PLAYER001_off_shield_walk_4dir_4f_64x64_v01.png
PLAYER001_off_dagger_idle_4dir_64x64_v01.png
PLAYER001_off_dagger_walk_4dir_4f_64x64_v01.png
```

`main` 與 `off` 是裝備槽的一部分。匕首檔名與資產路徑必須維持 `off_dagger`，不可合併或登記成主手武器。

## 分層與匯入

- 本體：`sprite/body/`。
- 單手劍：`weapon/main_hand/sword/`。
- 盾牌：`weapon/off_hand/shield/`。
- 匕首：`weapon/off_hand/dagger/`。
- 每方向裝備前後遮擋由裝備掛點/繪製順序處理；不要為每一種裝備組合另畫一張整身合成表。
- Godot 匯入使用 Nearest、關閉 mipmap 及濾波；確認 PNG alpha 有效、影格未裁切，切格後保持相同腳底位置。
