# PLAYER001 character assets

PLAYER001 是黑色短髮、銀白色仙俠服裝的男性劍士。裝備規則為單手劍主手，盾牌或匕首副手。劍＋盾牌與劍＋匕首使用同一角色本體搭配不同獨立副手素材。

- `asset_naming_spec.md`：影格、命名、分層及匯入規格。
- `asset_manifest.json`：正式素材預定路徑及參考圖清單。
- `weapon/equipment.json`：主／副手槽位與兩種裝備組合。
- `sprite/body/`：不含武器的角色本體。
- `weapon/main_hand/sword/`：單手劍。
- `weapon/off_hand/shield/`、`weapon/off_hand/dagger/`：分開管理的副手裝備。

目前完成的是素材架構和規格；正式角色、武器 Idle / Walk Sprite Sheet 尚未製作。參考圖只留在 `references/characters/`，不會直接匯入遊戲。既有移動、自動尋路及輸入系統未修改。
