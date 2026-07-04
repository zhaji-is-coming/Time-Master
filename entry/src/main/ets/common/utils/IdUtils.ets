export class IdUtils {
  static generate(): string {
    // 使用更大的随机数范围(0-999999999)降低碰撞概率
    const timestamp = Date.now();
    const random1 = Math.floor(Math.random() * 1000000000);
    const random2 = Math.floor(Math.random() * 1000000000);
    return `${timestamp}_${random1}_${random2}`;
  }
}
