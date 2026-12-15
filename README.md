# Ashen Delver

一款使用 Godot 4 制作的 2D 俯视角像素风 roguelite 原型。角色、敌人、房间与掉落物均由脚本绘制，不依赖外部图片或字体资源。

## 玩法

探索每层随机房间地图，击败敌人并收集遗物与临时强化，在宝箱房、商店和休息点补给，最后挑战本层 Boss。击败 Boss 后进入下一层；生命归零则本局结束，遗物与属性重置并回到起始大厅。

## 操作

| 操作 | 按键 |
| --- | --- |
| 移动 | WASD 或方向键 |
| 近战挥砍 | Space 或鼠标左键 |
| 远程投射 | F 或鼠标右键 |
| 交互 / 重新开始 | E |

## 如何运行

1. 安装 [Godot 4.2 或更新版本](https://godotengine.org/download/)。
2. 在 Godot 项目管理器中导入本目录的 `project.godot`。
3. 打开项目并运行主场景（F6/F5，默认主场景为 `scenes/main.tscn`）。

也可以在终端运行：

```sh
godot --path . 
```

## 仓库结构

```text
ashen-delver/
├── project.godot
├── README.md
├── LICENSE
├── .gitignore
├── scenes/
│   └── main.tscn
└── scripts/
    ├── main.gd             # 局内流程、地图、房间切换与重开
    ├── player.gd           # 玩家移动、属性、近战和投射物
    ├── enemy.gd            # 敌人类型、追击与攻击 AI
    ├── room_generator.gd   # 房间绘制、敌人与掉落物生成
    ├── projectile.gd       # 玩家和敌人的投射物
    ├── pickup.gd           # 遗物与临时道具拾取
    ├── item_system.gd      # 遗物和道具数据
    └── hud.gd               # 血条、金币、遗物、地图和提示
```

## 开发计划

- [x] 随机房间类型、基础地图与逐层 Boss
- [x] 玩家移动、近战、远程攻击及敌人 AI
- [x] 遗物、临时强化、宝箱、商店与休息点
- [x] 像素风 HUD、受击闪烁与死亡重开
- [ ] 增加更多敌人、遗物和房间事件
- [ ] 加入音效、动画与游戏手柄支持
- [ ] 完善地图分支、平衡性与存档选项

## 开源协议

本项目采用 MIT License，详见 [`LICENSE`](LICENSE)。
