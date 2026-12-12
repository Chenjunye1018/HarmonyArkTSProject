/** 可参与规则判断的环境指标 */
export enum Metric {
  TEMPERATURE = 'temperature',
  HUMIDITY = 'humidity',
  BRIGHTNESS = 'brightness'
}

/** 比较运算符 */
export enum Op {
  GT = '>',
  GTE = '>=',
  LT = '<',
  LTE = '<=',
  EQ = '='
}

/** 规则条件：当某指标满足比较关系时触发 */
export interface Condition {
  metric: Metric;
  op: Op;
  threshold: number;
}

/** 规则动作：把指定设备切到目标状态 */
export interface RuleAction {
  deviceId: string;
  targetOn: boolean;
  level: number;
}

/** 自动化规则 */
export class Rule {
  id: string;
  name: string;
  enabled: boolean;
  condition: Condition;
  action: RuleAction;

  constructor(id: string, name: string, enabled: boolean, condition: Condition, action: RuleAction) {
    this.id = id;
    this.name = name;
    this.enabled = enabled;
    this.condition = condition;
    this.action = action;
  }
}
