import { EnvSensor } from '../models/EnvSensor';

function rand(min: number, max: number): number {
  return min + Math.random() * (max - min);
}

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value));
}

/** 模拟环境传感器周期性读数变化，替代真实硬件数据 */
export class MockEnv {
  /** 初始环境读数 */
  static initial(): EnvSensor {
    return new EnvSensor(25.5, 55, 60);
  }

  /** 在上一次读数基础上做小幅随机波动，并限制在合理区间 */
  static next(prev: EnvSensor): EnvSensor {
    return new EnvSensor(
      Math.round(clamp(prev.temperature + rand(-0.6, 0.6), 16, 34) * 10) / 10,
      Math.round(clamp(prev.humidity + rand(-1.5, 1.5), 30, 80) * 10) / 10,
      Math.round(clamp(prev.brightness + rand(-3, 3), 0, 100))
    );
  }
}
