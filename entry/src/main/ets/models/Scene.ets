import { RuleAction } from './Rule';

/** 一键场景：批量执行一组设备动作 */
export class Scene {
  id: string;
  name: string;
  actions: RuleAction[];

  constructor(id: string, name: string, actions: RuleAction[]) {
    this.id = id;
    this.name = name;
    this.actions = actions;
  }
}
