import { EnvSensor } from '../models/EnvSensor';

/** 环境数据展示面板（温度 / 湿度 / 光照） */
@Component
export struct EnvPanel {
  env: EnvSensor = new EnvSensor(25.5, 55, 60);

  @Builder
  private item(label: string, value: string) {
    Column({ space: 4 }) {
      Text(label).fontSize(14).fontColor('#666666');
      Text(value).fontSize(20).fontWeight(FontWeight.Bold)
    }.layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Row({ space: 12 }) {
      this.item('温度', `${this.env.temperature}℃`);
      this.item('湿度', `${this.env.humidity}%`);
      this.item('光照', `${this.env.brightness}`);
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#F2F3F5')
    .borderRadius(12);
  }
}
