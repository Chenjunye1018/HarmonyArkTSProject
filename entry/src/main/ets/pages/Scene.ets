import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Scene } from '../models/Scene';
import { Device } from '../models/Device';
import { loadScenes, loadDevices, saveDevices } from '../store/AppStore';

/** 场景模式页：一键批量执行设备动作 */
@Entry
@Component
struct ScenePage {
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  @State scenes: Scene[] = [];

  aboutToAppear(): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    this.scenes = await loadScenes(this.context);
  }

  private async apply(scene: Scene): Promise<void> {
    const devices: Device[] = await loadDevices(this.context);
    const updated: Device[] = devices.map(d => {
      const action = scene.actions.find(a => a.deviceId === d.id);
      if (action) {
        return new Device(d.id, d.name, d.type, action.targetOn, action.level, d.room);
      }
      return d;
    });
    await saveDevices(this.context, updated);
    promptAction.showToast({ message: `已执行「${scene.name}」` });
  }

  build() {
    Column({ space: 12 }) {
      Text('场景模式').fontSize(20).fontWeight(FontWeight.Bold);

      List({ space: 12 }) {
        ForEach(this.scenes, (scene: Scene) => {
          ListItem() {
            Row() {
              Text(scene.name).fontSize(16).layoutWeight(1);
              Button('执行').onClick(() => this.apply(scene));
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Color.White)
            .borderRadius(12);
          }
        }, (scene: Scene) => scene.id);
      }
      .layoutWeight(1)
      .width('100%');

      Button('返回').onClick(() => router.back());
    }
    .padding(16)
    .width('100%')
    .height('100%');
  }
}
