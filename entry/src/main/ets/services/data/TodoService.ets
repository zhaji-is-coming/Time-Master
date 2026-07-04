import { TodoItem, createTodoItem } from '../../models/TodoItem';
import { AppConstants } from '../../common/constants/AppConstants';
import { StorageService } from '../storage/StorageService';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0001;
const TAG = 'TodoService';

export class TodoService {
  private static instance: TodoService;
  private storageService: StorageService = StorageService.getInstance();

  private constructor() {
  }

  public static getInstance(): TodoService {
    if (!TodoService.instance) {
      TodoService.instance = new TodoService();
    }
    return TodoService.instance;
  }

  public async getAll(): Promise<TodoItem[]> {
    const raw = await this.storageService.getString(AppConstants.KEY_TODOS, '[]');
    try {
      const items = JSON.parse(raw) as TodoItem[];
      return Array.isArray(items) ? items : [];
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Failed to parse todos: %{public}s', JSON.stringify(error));
      return [];
    }
  }

  public async add(title: string): Promise<TodoItem | null> {
    const trimmed = title.trim();
    if (trimmed.length === 0) {
      return null;
    }
    const items = await this.getAll();
    const newItem = createTodoItem(trimmed);
    items.unshift(newItem);
    await this.saveAll(items);
    return newItem;
  }

  public async delete(id: string): Promise<void> {
    const items = await this.getAll();
    const filtered = items.filter((item: TodoItem) => item.id !== id);
    await this.saveAll(filtered);
  }

  private async saveAll(items: TodoItem[]): Promise<void> {
    await this.storageService.setString(AppConstants.KEY_TODOS, JSON.stringify(items));
  }
}
