export interface TodoItem {
  id: string;
  title: string;
  createdAt: number;
}

export function createTodoItem(title: string): TodoItem {
  // 使用更大的随机数范围(0-999999999)降低碰撞概率
  const timestamp = Date.now();
  const random1 = Math.floor(Math.random() * 1000000000);
  const random2 = Math.floor(Math.random() * 1000000000);
  return {
    id: `${timestamp}_${random1}_${random2}`,
    title: title.trim(),
    createdAt: Date.now()
  };
}
