import { ImportantItem, createImportantItem } from '../../models/ImportantItem';
import { AppConstants } from '../../common/constants/AppConstants';
import { DateUtils } from '../../common/utils/DateUtils';
import { StorageService } from '../storage/StorageService';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0001;
const TAG = 'ImportantService';

export class ImportantService {
  private static instance: ImportantService;
  private storageService: StorageService = StorageService.getInstance();

  private constructor() {
  }

  public static getInstance(): ImportantService {
    if (!ImportantService.instance) {
      ImportantService.instance = new ImportantService();
    }
    return ImportantService.instance;
  }

  public async getAll(): Promise<ImportantItem[]> {
    const raw = await this.storageService.getString(AppConstants.KEY_IMPORTANT, '[]');
    try {
      const items = JSON.parse(raw) as ImportantItem[];
      return Array.isArray(items) ? items : [];
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Failed to parse important items: %{public}s', JSON.stringify(error));
      return [];
    }
  }

  public async getSorted(): Promise<ImportantItem[]> {
    const items = await this.getAll();
    const today = new Date();
    return items.sort((a: ImportantItem, b: ImportantItem) => {
      if (a.pinned !== b.pinned) {
        return a.pinned ? -1 : 1;
      }
      const daysA = DateUtils.diffInDays(today, DateUtils.parseDate(a.targetDate));
      const daysB = DateUtils.diffInDays(today, DateUtils.parseDate(b.targetDate));
      return daysA - daysB;
    });
  }

  public async add(title: string, targetDate: string, note?: string): Promise<ImportantItem | null> {
    const trimmed = title.trim();
    if (trimmed.length === 0 || targetDate.length === 0) {
      return null;
    }
    const items = await this.getAll();
    const newItem = createImportantItem(trimmed, targetDate, note);
    items.unshift(newItem);
    await this.saveAll(items);
    return newItem;
  }

  public async update(item: ImportantItem): Promise<void> {
    const items = await this.getAll();
    const index = items.findIndex((i: ImportantItem) => i.id === item.id);
    if (index >= 0) {
      items[index] = item;
      await this.saveAll(items);
    }
  }

  public async delete(id: string): Promise<void> {
    const items = await this.getAll();
    const filtered = items.filter((item: ImportantItem) => item.id !== id);
    await this.saveAll(filtered);
  }

  public async togglePin(id: string): Promise<void> {
    const items = await this.getAll();
    const target = items.find((item: ImportantItem) => item.id === id);
    if (target) {
      target.pinned = !target.pinned;
      await this.saveAll(items);
    }
  }

  private async saveAll(items: ImportantItem[]): Promise<void> {
    await this.storageService.setString(AppConstants.KEY_IMPORTANT, JSON.stringify(items));
  }
}
