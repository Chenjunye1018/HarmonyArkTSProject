/** 设备类型 */
export enum DeviceType {
  LIGHT = 'light',       // 顶灯
  AC = 'ac',             // 空调
  CURTAIN = 'curtain',   // 窗帘
  FAN = 'fan',           // 风扇
  SOCKET = 'socket'     // 插座
}

/**
 * 宿舍设备数据模型
 * level 含义随类型变化：灯=亮度 0-100；空调=设定温度；风扇=档位 0-3；窗帘=开合度 0-100；插座=电量上限
 */
@Observed
export class Device {
  id: string;
  name: string;
  type: DeviceType;
  on: boolean;
  level: number;
  room: string;

  constructor(id: string, name: string, type: DeviceType, on: boolean, level: number, room: string) {
    this.id = id;
    this.name = name;
    this.type = type;
    this.on = on;
    this.level = level;
    this.room = room;
  }
}
