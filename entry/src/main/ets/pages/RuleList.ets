import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { Rule } from '../models/Rule';
import { loadRules, saveRules } from '../store/AppStore';

/** 规则列表页：启停、删除、跳转新增规则 */
@Entry
@Component
struct RuleList {
  private context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  @State rules: Rule[] = [];

  aboutToAppear(): void {
    this.refresh();
  }

  private async refresh(): Promise<void> {
    this.rules = await loadRules(this.context);
  }

  private async toggle(rule: Rule, enabled: boolean): Promise<void> {
    this.rules = this.rules.map(r => {
      if (r.id === rule.id) {
        return new Rule(r.id, r.name, enabled, r.condition, r.action);
      }
      return r;
    });
    await saveRules(this.context, this.rules);
  }

  private async remove(ruleId: string): Promise<void> {
    this.rules = this.rules.filter(r => r.id !== ruleId);
    await saveRules(this.context, this.rules);
  }

  private describe(rule: Rule): string {
    return `当 ${rule.condition.metric} ${rule.condition.op} ${rule.condition.threshold} ` +
      `→ 设备 ${rule.action.deviceId} ${rule.action.targetOn ? '开启' : '关闭'}`;
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('自动化规则').fontSize(20).fontWeight(FontWeight.Bold);
        Blank();
        Button('新增规则')
          .onClick(() => router.pushUrl({ url: 'pages/RuleEdit' }));
      }

      List({ space: 12 }) {
        ForEach(this.rules, (rule: Rule) => {
          ListItem() {
            Column({ space: 8 }) {
              Row({ space: 12 }) {
                Text(rule.name).layoutWeight(1).fontSize(16);
                Button(rule.enabled ? '开' : '关')
                  .backgroundColor(rule.enabled ? '#2E7D32' : '#CCCCCC')
                  .fontColor(Color.White)
                  .fontSize(12)
                  .borderRadius(12)
                  .width(42)
                  .height(24)
                  .onClick(() => this.toggle(rule, !rule.enabled));
                Button('删除')
                  .fontColor('#B00020')
                  .onClick(() => this.remove(rule.id));
              }
              Text(this.describe(rule)).fontSize(12).fontColor('#666666');
            }
            .width('100%')
            .padding(12)
            .backgroundColor(Color.White)
            .borderRadius(12);
          }
        }, (rule: Rule) => `${rule.id}_${rule.enabled}`);
      }
      .layoutWeight(1)
      .width('100%')
      .height('100%');

      Button('返回').onClick(() => router.back());
    }
    .padding(16)
    .width('100%')
    .height('100%');
  }
}
