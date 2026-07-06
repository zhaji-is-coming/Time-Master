import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { AppConstants } from '../../common/constants/AppConstants';

const DOMAIN = 0x0001;
const TAG = 'StorageService';

export class StorageService {
  private static instance: StorageService;
  private prefs: preferences.Preferences | null = null;
  private isInitialized: boolean = false;

  private constructor() {
  }

  public static getInstance(): StorageService {
    if (!StorageService.instance) {
      StorageService.instance = new StorageService();
    }
    return StorageService.instance;
  }

  public async init(context: common.UIAbilityContext): Promise<void> {
    if (this.isInitialized) {
      return;
    }
    try {
      this.prefs = await preferences.getPreferences(context, AppConstants.STORAGE_NAME);
      this.isInitialized = true;
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Init storage failed: %{public}s', JSON.stringify(error));
    }
  }

  public async getString(key: string, defaultValue: string = ''): Promise<string> {
    if (!this.prefs) {
      return defaultValue;
    }
    try {
      return await this.prefs.get(key, defaultValue) as string;
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Get string failed: %{public}s', JSON.stringify(error));
      return defaultValue;
    }
  }

  public async setString(key: string, value: string): Promise<void> {
    if (!this.prefs) {
      return;
    }
    try {
      await this.prefs.put(key, value);
      await this.prefs.flush();
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Set string failed: %{public}s', JSON.stringify(error));
    }
  }

  public async getNumber(key: string, defaultValue: number = 0): Promise<number> {
    if (!this.prefs) {
      return defaultValue;
    }
    try {
      return await this.prefs.get(key, defaultValue) as number;
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Get number failed: %{public}s', JSON.stringify(error));
      return defaultValue;
    }
  }

  public async setNumber(key: string, value: number): Promise<void> {
    if (!this.prefs) {
      return;
    }
    try {
      await this.prefs.put(key, value);
      await this.prefs.flush();
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'Set number failed: %{public}s', JSON.stringify(error));
    }
  }
}
