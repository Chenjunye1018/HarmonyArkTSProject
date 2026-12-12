import { Rule, Op, Metric } from '../models/Rule';
import { Device } from '../models/Device';
import { EnvSensor } from '../models/EnvSensor';

/** 一次规则引擎触发产生的待执行动作 */
export interface RuleTrigger {
  ruleId: string;
  deviceId: string;
  targetOn: boolean;
  level: number;
}

/**
 * 规则引擎：根据当前环境读数与设备状态，判断哪些启用中的规则命中，
 * 返回需要执行的动作列表。引擎本身不直接改设备状态，由页面层应用动作，便于测试。
 */
export class RuleEngine {
  /** 比较运算 */
  static compare(actual: number, op: Op, threshold: number): boolean {
    switch (op) {
      case Op.GT:
        return actual > threshold;
      case Op.GTE:
        return actual >= threshold;
      case Op.LT:
        return actual < threshold;
      case Op.LTE:
        return actual <= threshold;
      case Op.EQ:
        return actual === threshold;
      default:
        return false;
    }
  }

  /** 取条件指标对应的环境数值 */
  private static metricValue(metric: Metric, env: EnvSensor): number {
    switch (metric) {
      case Metric.TEMPERATURE:
        return env.temperature;
      case Metric.HUMIDITY:
        return env.humidity;
      case Metric.BRIGHTNESS:
        return env.brightness;
      default:
        return 0;
    }
  }

  /**
   * 评估全部规则
   * @param rules 规则列表
   * @param env   当前环境读数
   * @param devices 当前设备列表
   * @returns 需要下发的动作列表（已过滤：规则停用、目标设备不存在、状态本就一致）
   */
  static evaluate(rules: Rule[], env: EnvSensor, devices: Device[]): RuleTrigger[] {
    const triggers: RuleTrigger[] = [];
    for (const rule of rules) {
      if (!rule.enabled) {
        continue;
      }
      const device = devices.find(d => d.id === rule.action.deviceId);
      if (!device) {
        continue;
      }
      const actual = RuleEngine.metricValue(rule.condition.metric, env);
      const hit = RuleEngine.compare(actual, rule.condition.op, rule.condition.threshold);
      // 命中条件且当前状态与目标状态不一致时，才下发动作，避免重复刷新
      if (hit && device.on !== rule.action.targetOn) {
        triggers.push({
          ruleId: rule.id,
          deviceId: device.id,
          targetOn: rule.action.targetOn,
          level: rule.action.level
        });
      }
    }
    return triggers;
  }

  /** 将触发动作应用到设备列表（直接改设备状态） */
  static applyTriggers(devices: Device[], triggers: RuleTrigger[]): void {
    for (const trigger of triggers) {
      const device = devices.find(d => d.id === trigger.deviceId);
      if (device) {
        device.on = trigger.targetOn;
        device.level = trigger.level;
      }
    }
  }
}
