/** 环境传感器读数（Mock 数据） */
export class EnvSensor {
  /** 温度，单位 ℃ */
  temperature: number;
  /** 湿度，单位 % */
  humidity: number;
  /** 光照强度 0-100 */
  brightness: number;

  constructor(temperature: number, humidity: number, brightness: number) {
    this.temperature = temperature;
    this.humidity = humidity;
    this.brightness = brightness;
  }
}
