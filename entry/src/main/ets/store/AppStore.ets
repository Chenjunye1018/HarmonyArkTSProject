import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { Device, DeviceType } from '../models/Device';
import { Rule, Metric, Op, Condition, RuleAction } from '../models/Rule';
import { Scene } from '../models/Scene';
import { EnvSensor } from '../models/EnvSensor';

const STORE_NAME = 'smart_dorm_pref';
const KEY_DEVICES = 'devices';
const KEY_RULES = 'rules';
const KEY_SCENES = 'scenes';
const KEY_ENV = 'env';

function getPref(context: common.UIAbilityContext): preferences.Preferences {
  return preferences.getPreferencesSync(context, { name: STORE_NAME });
}

/** 首次启动时的默认设备 */
function defaultDevices(): Device[] {
  return [
    new Device('d_light', '顶灯', DeviceType.LIGHT, false, 80, '宿舍'),
    new Device('d_ac', '空调', DeviceType.AC, false, 26, '宿舍'),
    new Device('d_curtain', '窗帘', DeviceType.CURTAIN, false, 0, '宿舍'),
    new Device('d_fan', '风扇', DeviceType.FAN, false, 2, '宿舍'),
    new Device('d_socket', '插座', DeviceType.SOCKET, false, 100, '宿舍')
  ];
}

/** 首次启动时的默认规则：温度 ≥ 26℃ 自动开空调 */
function defaultRules(): Rule[] {
  const condition: Condition = { metric: Metric.TEMPERATURE, op: Op.GTE, threshold: 26 };
  const action: RuleAction = { deviceId: 'd_ac', targetOn: true, level: 26 };
  return [new Rule('r_ac_hot', '高温自动开空调', true, condition, action)];
}

function defaultScenes(): Scene[] {
  const studyActions: RuleAction[] = [
    { deviceId: 'd_light', targetOn: true, level: 90 },
    { deviceId: 'd_curtain', targetOn: true, level: 100 },
    { deviceId: 'd_fan', targetOn: true, level: 2 }
  ];
  const sleepActions: RuleAction[] = [
    { deviceId: 'd_light', targetOn: false, level: 0 },
    { deviceId: 'd_curtain', targetOn: false, level: 0 },
    { deviceId: 'd_fan', targetOn: false, level: 0 }
  ];
  const awayActions: RuleAction[] = [
    { deviceId: 'd_light', targetOn: false, level: 0 },
    { deviceId: 'd_ac', targetOn: false, level: 0 },
    { deviceId: 'd_fan', targetOn: false, level: 0 },
    { deviceId: 'd_socket', targetOn: false, level: 0 }
  ];
  return [
    new Scene('s_study', '自习模式', studyActions),
    new Scene('s_sleep', '睡眠模式', sleepActions),
    new Scene('s_away', '离开模式', awayActions)
  ];
}

// ---------- 读取 ----------

export async function loadDevices(context: common.UIAbilityContext): Promise<Device[]> {
  const pref = getPref(context);
  const raw: string = pref.getSync(KEY_DEVICES, '') as string;
  if (!raw) {
    return defaultDevices();
  }
  const parsed: Device[] = JSON.parse(raw) as Device[];
  return parsed.map(d => new Device(d.id, d.name, d.type, d.on, d.level, d.room));
}

export async function loadRules(context: common.UIAbilityContext): Promise<Rule[]> {
  const pref = getPref(context);
  const raw: string = pref.getSync(KEY_RULES, '') as string;
  if (!raw) {
    return defaultRules();
  }
  const parsed: Rule[] = JSON.parse(raw) as Rule[];
  return parsed.map(r => new Rule(r.id, r.name, r.enabled, r.condition, r.action));
}

export async function loadScenes(context: common.UIAbilityContext): Promise<Scene[]> {
  const pref = getPref(context);
  const raw: string = pref.getSync(KEY_SCENES, '') as string;
  if (!raw) {
    return defaultScenes();
  }
  const parsed: Scene[] = JSON.parse(raw) as Scene[];
  return parsed.map(s => new Scene(s.id, s.name, s.actions));
}

export async function loadEnv(context: common.UIAbilityContext): Promise<EnvSensor> {
  const pref = getPref(context);
  const raw: string = pref.getSync(KEY_ENV, '') as string;
  if (!raw) {
    return new EnvSensor(25.5, 55, 60);
  }
  const parsed: EnvSensor = JSON.parse(raw) as EnvSensor;
  return new EnvSensor(parsed.temperature, parsed.humidity, parsed.brightness);
}

// ---------- 写入 ----------

export async function saveDevices(context: common.UIAbilityContext, devices: Device[]): Promise<void> {
  const pref = getPref(context);
  pref.putSync(KEY_DEVICES, JSON.stringify(devices));
  await pref.flush();
}

export async function saveRules(context: common.UIAbilityContext, rules: Rule[]): Promise<void> {
  const pref = getPref(context);
  pref.putSync(KEY_RULES, JSON.stringify(rules));
  await pref.flush();
}

export async function saveScenes(context: common.UIAbilityContext, scenes: Scene[]): Promise<void> {
  const pref = getPref(context);
  pref.putSync(KEY_SCENES, JSON.stringify(scenes));
  await pref.flush();
}

export async function saveEnv(context: common.UIAbilityContext, env: EnvSensor): Promise<void> {
  const pref = getPref(context);
  pref.putSync(KEY_ENV, JSON.stringify(env));
  await pref.flush();
}
