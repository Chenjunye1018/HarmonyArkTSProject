import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Device, DeviceType } from '../models/Device';
import { loadDevices, saveDevices } from '../store/AppStore';

interface DetailParams {
  deviceId: string;
}

/** 设备详情页：开关与档位调节 */
@Entry
@Component
struct DeviceDetail {
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  @State deviceId: string = '';
  @State device: Device = new Device('', '', DeviceType.LIGHT, false, 0, '');

  aboutToAppear(): void {
    const params = router.getParams() as DetailParams;
    this.deviceId = params ? params.deviceId : '';
    this.refresh();
  }

  private async refresh(): Promise<void> {
    const devices = await loadDevices(this.context);
    const found = devices.find(d => d.id === this.deviceId);
    if (found) {
      this.device = found;
    }
  }

  private async persist(): Promise<void> {
    const devices = await loadDevices(this.context);
    const target = devices.find(d => d.id === this.deviceId);
    if (target) {
      target.on = this.device.on;
      target.level = this.device.level;
      await saveDevices(this.context, devices);
    }
  }

  build() {
    Column({ space: 20 }) {
      Text(this.device.name).fontSize(24).fontWeight(FontWeight.Bold);

      Row({ space: 12 }) {
        Text('电源').fontSize(16);
        Toggle({ type: ToggleType.Switch, isOn: this.device.on })
          .onChange((isOn: boolean) => {
            this.device = new Device(this.device.id, this.device.name, this.device.type,
              isOn, this.device.level, this.device.room);
            this.persist();
          });
      }

      Row({ space: 12 }) {
        Text('档位').fontSize(16);
        Slider({ value: this.device.level, min: 0, max: 100, step: 1 })
          .layoutWeight(1)
          .onChange((value: number) => {
            const level = Math.round(value);
            this.device = new Device(this.device.id, this.device.name, this.device.type,
              this.device.on, level, this.device.room);
            this.persist();
          });
      }

      Button('返回').onClick(() => router.back());
    }
    .padding(16)
    .width('100%')
    .height('100%');
  }
}
