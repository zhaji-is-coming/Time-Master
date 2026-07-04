export interface ImportantItem {
  id: string;
  title: string;
  targetDate: string;
  note?: string;
  pinned: boolean;
  createdAt: number;
}

export function createImportantItem(title: string, targetDate: string, note?: string): ImportantItem {
  // 使用更大的随机数范围(0-999999999)降低碰撞概率
  const timestamp = Date.now();
  const random1 = Math.floor(Math.random() * 1000000000);
  const random2 = Math.floor(Math.random() * 1000000000);
  return {
    id: `${timestamp}_${random1}_${random2}`,
    title: title.trim(),
    targetDate: targetDate,
    note: note?.trim(),
    pinned: false,
    createdAt: Date.now()
  };
}
