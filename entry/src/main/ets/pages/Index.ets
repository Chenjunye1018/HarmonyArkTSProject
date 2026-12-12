import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Device } from '../models/Device';
import { Rule } from '../models/Rule';
import { Scene } from '../models/Scene';
import { EnvSensor } from '../models/EnvSensor';
import { MockEnv } from '../mock/MockEnv';
import { RuleEngine } from '../engine/RuleEngine';
import {
  loadDevices, loadRules, loadScenes, loadEnv,
  saveDevices, saveEnv
} from '../store/AppStore';
import { EnvPanel } from '../components/EnvPanel';

interface DetailParams {
  deviceId: string;
}

/** 首页：环境总览 + 设备列表 + 规则/场景入口 */
@Entry
@Component
struct Index {
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  @State devices: Device[] = [];
  @State rules: Rule[] = [];
  @State scenes: Scene[] = [];
  @State env: EnvSensor = MockEnv.initial();
  private timer: number = -1;

  aboutToAppear(): void {
    this.initData();
    // 每 5 秒模拟一次环境读数刷新，并触发规则评估
    this.timer = setInterval(() => this.tick(), 5000);
  }

  aboutToDisappear(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
    }
  }

  // 从详情页 / 场景页返回首页时，重新读取本地保存的状态
  onPageShow(): void {
    this.reloadOnShow();
  }

  private async reloadOnShow(): Promise<void> {
    this.devices = await loadDevices(this.context);
    this.rules = await loadRules(this.context);
    this.scenes = await loadScenes(this.context);
  }

  private async initData(): Promise<void> {
    this.devices = await loadDevices(this.context);
    this.rules = await loadRules(this.context);
    this.scenes = await loadScenes(this.context);
    this.env = await loadEnv(this.context);
  }

  /** 周期刷新：更新 Mock 环境 → 规则评估 → 应用动作 → 持久化 */
  private async tick(): Promise<void> {
    this.env = MockEnv.next(this.env);
    const triggers = RuleEngine.evaluate(this.rules, this.env, this.devices);
    RuleEngine.applyTriggers(this.devices, triggers);
    // 重新生成设备实例，保证界面状态同步刷新
    this.devices = this.devices.map(d =>
    new Device(d.id, d.name, d.type, d.on, d.level, d.room));
    await saveEnv(this.context, this.env);
    await saveDevices(this.context, this.devices);
  }

  /** 设备开关切换：更新状态并持久化，生成新实例触发界面刷新 */
  private async toggleDevice(deviceId: string, isOn: boolean): Promise<void> {
    this.devices = this.devices.map(d => {
      if (d.id === deviceId) {
        return new Device(d.id, d.name, d.type, isOn, d.level, d.room);
      }
      return d;
    });
    await saveDevices(this.context, this.devices);
  }

  private openDetail(deviceId: string): void {
    const params: DetailParams = { deviceId };
    router.pushUrl({ url: 'pages/DeviceDetail', params });
  }

  build() {
    Column({ space: 12 }) {
      EnvPanel({ env: this.env });

      Row({ space: 12 }) {
        Button('规则管理')
          .layoutWeight(1)
          .onClick(() => router.pushUrl({ url: 'pages/RuleList' }));
        Button('场景模式')
          .layoutWeight(1)
          .onClick(() => router.pushUrl({ url: 'pages/Scene' }));
      }

      List({ space: 12 }) {
        ForEach(this.devices, (device: Device) => {
          ListItem() {
            Row({ space: 12 }) {
              Column({ space: 4 }) {
                Text(device.name).fontSize(16).fontWeight(FontWeight.Medium);
                Text(device.on ? '运行中' : '已关闭')
                  .fontSize(12)
                  .fontColor(device.on ? '#2E7D32' : '#999999');
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .onClick(() => this.openDetail(device.id));

              Button(device.on ? '开' : '关')
                .backgroundColor(device.on ? '#2E7D32' : '#CCCCCC')
                .fontColor(Color.White)
                .fontSize(12)
                .borderRadius(13)
                .width(46)
                .height(26)
                .onClick(() => this.toggleDevice(device.id, !device.on));
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12);
          }
        }, (device: Device) => `${device.id}_${device.on}_${device.level}`);
      }
      .layoutWeight(1)
      .width('100%')
      .height('100%');
    }
    .padding(16)
    .width('100%')
    .height('100%');
  }
}
