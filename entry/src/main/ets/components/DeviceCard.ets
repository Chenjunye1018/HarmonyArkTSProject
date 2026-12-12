/** 设备卡片：名称、状态开关、档位；点击卡片进入详情页 */
@Component
export struct DeviceCard {
  @Prop deviceId: string = '';
  @Prop name: string = '';
  @Prop on: boolean = false;
  onTap: (deviceId: string) => void = () => {};
  onToggle: (deviceId: string, isOn: boolean) => void = () => {};

  private statusText(): string {
    return this.on ? '运行中' : '已关闭';
  }

  build() {
    Row({ space: 12 }) {
      // 左侧文字区域点击进入详情页；右侧是独立开关，避免事件互相干扰
      Column({ space: 4 }) {
        Text(this.name).fontSize(16).fontWeight(FontWeight.Medium);
        Text(this.statusText()).fontSize(12).fontColor(this.on ? '#2E7D32' : '#999999');
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .onClick(() => this.onTap(this.deviceId));

      Button({ type: ButtonType.Normal }) {
        Row() {
          Circle({ width: 20, height: 20 }).fill(Color.White);
        }
        .justifyContent(this.on ? FlexAlign.End : FlexAlign.Start)
        .width('100%')
        .height('100%');
      }
      .padding({ left: 3, right: 3 })
      .backgroundColor(this.on ? '#2E7D32' : '#CCCCCC')
      .borderRadius(13)
      .width(46)
      .height(26)
      .onClick(() => this.onToggle(this.deviceId, !this.on));
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12);
  }
}
