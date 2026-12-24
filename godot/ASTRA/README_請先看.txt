《失落的星界》Godot 4.8 專案 v0.2

本版依照使用者選擇：
- 美術：B 現代日系像素風（目前仍是程式繪製佔位素材，尚未導入正式美術）
- 視角：Top-down 俯視角
- 畫面：Responsive，自適應視窗比例
- 專案結構：scenes / scripts / assets / data / ui（ui 腳本目前位於 scripts/ui）

匯入：
1. 解壓縮 ZIP。
2. Godot Project Manager -> Import。
3. 選取本資料夾的 project.godot。
4. 開啟後按 F6 執行目前場景，或 F5 執行主專案。

操作：
- WASD / 方向鍵：移動
- E：與 NPC 交談或關閉對話
- 右上角「設定」：開啟設定面板
- 設定面板目前可切換全螢幕
- ESC：切換設定面板

本版重構：
- 玩家場景獨立：scenes/characters/player.tscn
- 玩家控制獨立：scripts/characters/player_controller.gd
- 村莊控制獨立：scripts/world/village_controller.gd
- HUD/對話/設定獨立：scripts/ui/game_hud.gd
- 基本碰撞形狀已加入 Player
- 自適應畫面：canvas_items + aspect expand

注意：
這是可操作開發原型，不是完成版美術。角色、NPC、建築仍是程式繪製佔位圖。
下一階段應導入可替換 Sprite2D/TileMapLayer 素材，建立真正的美術資產工作流。
