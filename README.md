# 智舍管家 · 智能宿舍联动控制台

> 课程大作业 · 主题三：智能场景规则编排与交互仿真系统
> 独立完成 · GitHub 账号：`Chenjunye1018`

## 一、功能说明

模拟一间学生宿舍的设备与环境，支持：

- **环境总览**：温度、湿度、光照等 Mock 环境数据周期性刷新展示。
- **设备控制**：顶灯、空调、窗帘、风扇、插座的开关与档位调节。
- **规则编排**：配置「条件 → 动作」自动化规则，支持新增、删除、启停；规则引擎按当前环境读数判断并触发联动。
- **场景模式**：自习、睡眠、离开三种模式，一键批量执行设备动作。
- **本地持久化**：设备状态、规则、场景与环境读数存入 Preferences，杀进程重启后自动恢复。

## 二、开发环境

- DevEco Studio：5.0.5
- 开发语言：ArkTS
- 模型：Stage 模型
- Compatible SDK / API 版本：【按 `build-profile.json5` 里的实际版本填写】
- 运行设备：本地模拟器 Huawei_Phone1

## 三、运行方法

1. 用 DevEco Studio 打开本工程，等待依赖同步完成。
2. 选择本地模拟器，点击运行（Run）。
3. 首页查看环境数据与设备列表；进入「规则管理」新增规则；进入「场景模式」执行场景。

## 四、运行截图

| 页面 | 截图 |
|---|---|
| 首页总览 | ![首页](docs/images/index.png) |
| 设备详情 | ![设备详情](docs/images/device-detail.png) |
| 规则列表 | ![规则列表](docs/images/rule-list.png) |
| 新增规则 | ![新增规则](docs/images/rule-edit.png) |
| 场景模式 | ![场景模式](docs/images/scene.png) |
| 场景执行结果 | ![场景执行](docs/images/scene-apply.png) |
| 规则联动触发 | ![规则触发](docs/images/rule-trigger.png) |
| 重启前状态 | ![重启前](docs/images/restore-before.png) |
| 重启后恢复 | ![重启后](docs/images/restore-after.png) |
| 工程目录树 | ![目录树](docs/images/project-tree.png) |

## 五、运行录屏

[操作录屏 demo.mp4](docs/video/demo.mp4)

## 六、目录结构

```text
entry/src/main/ets/
├── models/      数据模型：Device / EnvSensor / Rule / Scene
├── engine/      规则引擎 RuleEngine
├── store/       Preferences 本地持久化读写
├── mock/        环境数据模拟
├── components/   复用组件 EnvPanel / DeviceCard
└── pages/       页面 Index / DeviceDetail / RuleList / RuleEdit / Scene
