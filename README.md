# Apex 赛道 HUD

Apex 是面向室外卡丁车和封闭赛道的 Rokid 智能眼镜原型，在单绿 HUD 中显示当前圈时、赛道走线、车辆位置、车速和双轴 G 力。

## 当前版本

- 进入应用即开始离线回放，每 10 秒一圈。虚构赛道包含主直道、S 弯和发卡弯。
- 上排显示圈时、Delta 和最佳圈时（BEST）。下排显示赛道位置、车速和 G 力偏移球。
- 位置、车速和双轴 G 力均由同一条平滑轨迹推导。Delta 和 BEST 使用预设数据。
- 主 HUD 无按键、触控或菜单。GPS 定位、自动计圈、手机端 GPX 同步和语音交互尚未接入。

当前版本用于界面预览和静止试戴。驾驶中使用的可读性与注意力影响尚未验证。

## 本地预览与打包

应用使用 [Rokid AIUI](https://github.com/yodaos-project/AIUI) 和 Ink。安装 Node.js 与 AIX CLI 后，在仓库根目录执行：

```sh
npm install -g @yodaos-pkg/aix-cli@0.13.0
mkdir -p build
aix check ./agent
aix pack ./agent -o ./build/apex.aix
aix preview ./build/apex.aix --html-out ./build/apex-preview.html
```

用浏览器打开 `build/apex-preview.html`。真机调试需在眼镜端开启开发者模式并通过 ADB 连接，再执行 `aix install ./agent`。真机渲染与可读性仍待验证。

## 源码入口

| 路径 | 用途 |
| --- | --- |
| `agent/app.json` | 应用入口、页面与组件注册 |
| `agent/pages/apex/index.ink` | 主 HUD、Canvas 绘制与回放生命周期 |
| `agent/pages/apex/simulation.js` | 赛道几何、10 秒回放与遥测数据 |
| `agent/pages/index/`、`agent/widgets/status/` | 设备状态诊断页与组件 |
