import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Device } from '../models/Device';
import { Rule, Metric, Op, Condition, RuleAction } from '../models/Rule';
import { loadDevices, loadRules, saveRules } from '../store/AppStore';

const METRIC_OPTIONS: Metric[] = [Metric.TEMPERATURE, Metric.HUMIDITY, Metric.BRIGHTNESS];
const OP_OPTIONS: Op[] = [Op.GT, Op.GTE, Op.LT, Op.LTE, Op.EQ];

interface OptionItem {
  value: string;
}

/** 新增规则页：条件 + 动作表单，带输入校验 */
@Entry
@Component
struct RuleEdit {
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  @State devices: Device[] = [];
  @State deviceOptionList: OptionItem[] = [];
  @State name: string = '';
  @State metricIndex: number = 0;
  @State opIndex: number = 0;
  @State thresholdText: string = '';
  @State deviceId: string = '';
  @State targetOn: boolean = true;
  @State levelText: string = '0';
  @State error: string = '';

  private metricOptionList: OptionItem[] = METRIC_OPTIONS.map(m => {
    const item: OptionItem = { value: m };
    return item;
  });

  private opOptionList: OptionItem[] = OP_OPTIONS.map(o => {
    const item: OptionItem = { value: o };
    return item;
  });

  aboutToAppear(): void {
    this.initDevices();
  }

  private async initDevices(): Promise<void> {
    this.devices = await loadDevices(this.context);
    this.deviceOptionList = this.devices.map(d => {
      const item: OptionItem = { value: d.name };
      return item;
    });
    if (this.devices.length > 0) {
      this.deviceId = this.devices[0].id;
    }
  }

  /** 表单校验：名称非空、阈值为数字且在合理区间、已选设备 */
  private validate(): boolean {
    const threshold = Number(this.thresholdText);
    if (this.name.trim().length === 0) {
      this.error = '规则名称不能为空';
      return false;
    }
    if (this.thresholdText.trim().length === 0 || Number.isNaN(threshold)) {
      this.error = '阈值必须是数字';
      return false;
    }
    if (threshold < 0 || threshold > 100) {
      this.error = '阈值需在 0-100 之间';
      return false;
    }
    if (this.deviceId.length === 0) {
      this.error = '请选择目标设备';
      return false;
    }
    this.error = '';
    return true;
  }

  private async save(): Promise<void> {
    if (!this.validate()) {
      return;
    }
    const threshold = Number(this.thresholdText);
    const level = Number(this.levelText) || 0;
    const condition: Condition = {
      metric: METRIC_OPTIONS[this.metricIndex],
      op: OP_OPTIONS[this.opIndex],
      threshold
    };
    const action: RuleAction = {
      deviceId: this.deviceId,
      targetOn: this.targetOn,
      level
    };
    const rule = new Rule(`r_${Date.now()}`, this.name.trim(), true, condition, action);
    const rules = await loadRules(this.context);
    rules.push(rule);
    await saveRules(this.context, rules);
    router.back();
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        Text('新增规则').fontSize(20).fontWeight(FontWeight.Bold);

        TextInput({ placeholder: '规则名称，如：高温自动开空调' })
          .onChange((value: string) => { this.name = value; });

        Row({ space: 12 }) {
          Select(this.metricOptionList)
            .selected(this.metricIndex)
            .onSelect((index: number) => { this.metricIndex = index; });
          Select(this.opOptionList)
            .selected(this.opIndex)
            .onSelect((index: number) => { this.opIndex = index; });
          TextInput({ placeholder: '阈值' })
            .type(InputType.Number)
            .layoutWeight(1)
            .onChange((value: string) => { this.thresholdText = value; });
        }

        Select(this.deviceOptionList)
          .onSelect((index: number) => { this.deviceId = this.devices[index].id; });

        Row({ space: 12 }) {
          Text('目标状态');
          Toggle({ type: ToggleType.Switch, isOn: this.targetOn })
            .onChange((isOn: boolean) => { this.targetOn = isOn; });
        }

        TextInput({ placeholder: '目标档位 0-100' })
          .type(InputType.Number)
          .onChange((value: string) => { this.levelText = value; });

        if (this.error.length > 0) {
          Text(this.error).fontColor('#B00020').fontSize(13);
        }

        Row({ space: 12 }) {
          Button('取消').layoutWeight(1).onClick(() => router.back());
          Button('保存规则').layoutWeight(1).onClick(() => this.save());
        }
      }
      .padding(16)
      .width('100%');
    }
    .width('100%')
    .height('100%');
  }
}
