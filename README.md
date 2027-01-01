# APBUMoney

> **作者：xsfnb** · 官方仓库：[github.com/xsfnb/APBUMoney](https://github.com/xsfnb/APBUMoney)
> 官方版本免费发布；如果你是从其他渠道购买或下载的，请核对上面的官方仓库和 Release。

一个面向 **ALL PASSENGERS BUCKLE UP（Demo）** 的独立 UE4SS Lua 模组：按 **F8** 给房间里的公司资金加 **$10,000**，仅**房主/服务器权威**生效，最高累计到 **$99,999**。

本仓库是从 APBUFly 的 F8 加钱实现中提取出的独立版本，只包含这一个功能。

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## 功能

- **F8 加钱**：每按一次 `F8`，给 `TJGameState.Money` 增加 `$10,000`；如果会超过上限，就停在 `$99,999`。
- **仅房主/权威端**：先检查本地 `PlayerState.bHost`，读不到时再用 `plane.Role == 3` 判断。客机端按 F8 只会写日志 `Money: skipped - host/authority only`，不会改房间资金。
- **只改 Money**：不会修改 `QuotaEarned`、`Quota`、天数、航班数、星级或任务状态。
- **写入回读验证**：先直接写 `gs.Money`，失败时再尝试 `gs:SetPropertyValue("Money", target)`；只有回读值确实等于目标值才记录成功。
- **无其他功能**：没有传送、飞天、加速、无敌、清理杂物或玩家抓取相关功能。

## 安装

### 需要

- Windows 上的 **ALL PASSENGERS BUCKLE UP Demo**（已在 build `27472029` 上验证）
- **UE4SS 4.0.0**（本仓库不含 UE4SS 本体，请从 [UE4SS Releases](https://github.com/UE4SS-RE/RE-UE4SS/releases) 下载并按它的说明安装）

### 步骤

1. 从本仓库的 [Releases](../../releases/latest) 下载最新 zip，或直接克隆仓库后使用 `mod\APBUMoney` 文件夹。
2. 解压 zip，把其中的 `APBUMoney` 文件夹放到：
   `<游戏目录>\TrashJet\Binaries\Win64\ue4ss\Mods\`
3. 打开 `ue4ss\Mods\mods.txt`，在 `Keybinds : 1` 之前加一行：

   ```text
   APBUMoney : 1
   ```

   仓库根目录的 [mods.txt.snippet](mods.txt.snippet) 里也有这行。
4. 确认 `Mods\APBUMoney\enabled.txt` 存在。
5. **完全退出游戏后重新启动**。

启动后打开 `ue4ss\UE4SS.log`，能看到下面这行就表示加载成功：

```text
[APBUMoney] Loaded. F8 = add $10000 to company money (host/authority only, cap $99999)
```

> **不要同时启用 APBUMoney 和 APBUFly**：APBUFly 也绑定了 F8 加钱。两者同时启用时，按一次 F8 可能出现重复加钱或日志重复。

## 使用

1. 自己创建房间（或单人进对局），确保本地玩家是房主/服务器权威。
2. 进入对局后按一次 `F8`，公司资金增加 `$10,000`。
3. 继续按可以继续加，但总资金不会超过 `$99,999`。
4. 到达上限后再按 F8，会打印 `already at cap`，不会继续增加。

## 日志

所有日志都以 `[APBUMoney]` 开头，并写入 `ue4ss\UE4SS.log`。常见行：

```text
Loaded. F8 = add $10000 to company money (host/authority only, cap $99999)
Money: $1234 -> $11234 (+$10000, cap=$99999, host=true, phase=1)
Money: already at cap ($99999, cap=$99999) - no change
Money: skipped - host/authority only
Money: waiting - TJGameState is not available
Money: failed to write TJGameState.Money (current=... target=... direct=... setProperty=... readback=...)
```

## 为什么 F8 没有生效？

按可能性从高到低：

1. **你不是房主。** 日志会是 `Money: skipped - host/authority only`。资金是服务器权威字段，客机端无法改变房间资金。
2. **还没进入对局。** 日志会是 `Money: waiting - TJGameState is not available`。需要先进入有 `TJGameState` 的对局。
3. **资金已经到上限。** 日志会是 `already at cap`，当前版本上限是 `$99,999`。
4. **模组没加载。** 检查 `mods.txt` 里是否有 `APBUMoney : 1`，以及 `UE4SS.log` 里是否有 `[APBUMoney] Loaded`。
5. **游戏更新后字段不可写。** 日志会出现 `failed to write TJGameState.Money`，说明游戏内部字段或结构变了，需要更新模组。

## 配置

参数在 [mod/APBUMoney/scripts/main.lua](mod/APBUMoney/scripts/main.lua) 顶部：

```lua
local MONEY_KEY = Key.F8
local MONEY_ADD_AMOUNT = 10000
local MONEY_CAP = 99999
```

- `MONEY_ADD_AMOUNT`：每次按 F8 增加的金额，默认 `10000`。
- `MONEY_CAP`：资金上限，默认 `99999`。
- `MONEY_KEY`：触发键，默认 `Key.F8`；必须使用 UE4SS 的 Key 常量。
- 修改后需要**完全重启游戏**，Lua 不会热更新。

## 兼容性与限制

- 目标是 Demo build `27472029` 和 UE4SS `4.0.0`。游戏更新后内部字段可能变化，届时需要重新核对 `TJGameState.Money` 是否仍可写。
- 仅在本地玩家是房主/服务器权威时生效。
- 本模组是**游戏模组**，不是游戏本体的一部分；它不修改游戏 exe、pak 或存档，只写入当前进程里的 `TJGameState.Money`。
- 多人联机时，房间内所有玩家看到的公司资金跟随房主端的 `TJGameState.Money`。

## 从源码构建

仓库根目录的 `build.ps1` 会生成一个只包含 `APBUMoney` 模组文件夹的发布 zip：

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1 -Version 1.0.1
```

输出文件为 `dist\APBUMoney-v1.0.1.zip`。把 `APBUMoney` 文件夹解压到 `ue4ss\Mods\` 即可。

## 仓库结构

```text
APBUMoney/
├─ mod/APBUMoney/            # 复制到 ue4ss\Mods\ 的内容
│  ├─ scripts/main.lua       # 模组源码
│  ├─ enabled.txt
│  ├─ INSTALL.txt
│  └─ LICENSE
├─ build.ps1                 # 生成发布 zip
├─ mods.txt.snippet          # 需要加到 UE4SS mods.txt 的启用行
├─ CHANGELOG.md
├─ LICENSE
└─ README.md
```

## English summary

**APBUMoney** is a small, focused UE4SS Lua mod for **ALL PASSENGERS BUCKLE UP (Demo)**. It adds an **F8** host-only company money action.

- Each F8 press adds `$10,000` to `TJGameState.Money`, stopping at `$99,999`.
- Works only when you are the host/server authority. Guest presses are skipped and logged.
- Only `Money` is changed; quota progress, day, flights, stars and missions are untouched.
- The write is read back and verified; if direct assignment fails, `SetPropertyValue("Money", ...)` is tried.
- Requires UE4SS 4.0.0 and an existing UE4SS installation. Tested against game build `27472029`.
- Do not enable APBUMoney and APBUFly at the same time; both bind F8.
- MIT licensed.

## Credits

- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) — the Lua modding runtime.
- The F8 implementation originally lived in the larger APBUFly mod and is published here as a focused standalone.

## License

[MIT](LICENSE) © 2026 xsfnb
