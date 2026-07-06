import { vibrator } from '@kit.SensorServiceKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import {
  DEFAULT_POMODORO_CONFIG,
  PomodoroConfig,
  PomodoroPhase,
  PomodoroSession
} from '../../models/PomodoroState';
import { AppConstants } from '../../common/constants/AppConstants';
import { StorageService } from '../storage/StorageService';

const DOMAIN = 0x0001;
const TAG = 'PomodoroService';

type SessionListener = (session: PomodoroSession) => void;
type PhaseCompleteListener = (phase: PomodoroPhase) => void;

function cloneConfig(config: PomodoroConfig): PomodoroConfig {
  return {
    focusMinutes: config.focusMinutes,
    shortBreakMinutes: config.shortBreakMinutes,
    longBreakMinutes: config.longBreakMinutes,
    longBreakInterval: config.longBreakInterval
  };
}

function cloneSession(session: PomodoroSession): PomodoroSession {
  return {
    phase: session.phase,
    remainingSeconds: session.remainingSeconds,
    isRunning: session.isRunning,
    todayCompletedCount: session.todayCompletedCount,
    completedInCycle: session.completedInCycle
  };
}

export class PomodoroService {
  private static instance: PomodoroService;
  private storageService: StorageService = StorageService.getInstance();
  private config: PomodoroConfig = cloneConfig(DEFAULT_POMODORO_CONFIG);
  private session: PomodoroSession = PomodoroService.createInitialSession();
  private timerId: number = -1;
  private sessionListener: SessionListener | null = null;
  private phaseCompleteListener: PhaseCompleteListener | null = null;
  private lastStatsDate: string = '';

  private constructor() {
  }

  public static getInstance(): PomodoroService {
    if (!PomodoroService.instance) {
      PomodoroService.instance = new PomodoroService();
    }
    return PomodoroService.instance;
  }

  private static createInitialSession(): PomodoroSession {
    return {
      phase: 'idle',
      remainingSeconds: DEFAULT_POMODORO_CONFIG.focusMinutes * 60,
      isRunning: false,
      todayCompletedCount: 0,
      completedInCycle: 0
    };
  }

  public setSessionListener(listener: SessionListener | null): void {
    this.sessionListener = listener;
  }

  public setPhaseCompleteListener(listener: PhaseCompleteListener | null): void {
    this.phaseCompleteListener = listener;
  }

  public async load(): Promise<void> {
    const configRaw = await this.storageService.getString(AppConstants.KEY_POMODORO_CONFIG, '');
    if (configRaw.length > 0) {
      try {
        this.config = JSON.parse(configRaw) as PomodoroConfig;
      } catch {
        this.config = cloneConfig(DEFAULT_POMODORO_CONFIG);
      }
    }
    await this.loadTodayStats();
    this.resetToIdle();
  }

  public getConfig(): PomodoroConfig {
    return cloneConfig(this.config);
  }

  public getSession(): PomodoroSession {
    return cloneSession(this.session);
  }

  public async saveConfig(config: PomodoroConfig): Promise<void> {
    this.config = cloneConfig(config);
    await this.storageService.setString(AppConstants.KEY_POMODORO_CONFIG, JSON.stringify(this.config));
    if (!this.session.isRunning && this.session.phase === 'idle') {
      this.session.remainingSeconds = this.config.focusMinutes * 60;
      this.notifySession();
    }
  }

  public start(): void {
    if (this.session.phase === 'idle') {
      this.session.phase = 'focus';
      this.session.remainingSeconds = this.config.focusMinutes * 60;
    }
    this.session.isRunning = true;
    this.startTimer();
    this.notifySession();
  }

  public pause(): void {
    this.session.isRunning = false;
    this.stopTimer();
    this.notifySession();
  }

  public reset(): void {
    this.stopTimer();
    this.resetToIdle();
    this.notifySession();
  }

  public destroy(): void {
    this.stopTimer();
    this.sessionListener = null;
    this.phaseCompleteListener = null;
  }

  private resetToIdle(): void {
    this.session.phase = 'idle';
    this.session.remainingSeconds = this.config.focusMinutes * 60;
    this.session.isRunning = false;
  }

  private startTimer(): void {
    this.stopTimer();
    this.timerId = setInterval(() => {
      if (!this.session.isRunning) {
        return;
      }
      if (this.session.remainingSeconds > 0) {
        this.session.remainingSeconds--;
        this.notifySession();
        return;
      }
      this.handlePhaseComplete();
    }, 1000);
  }

  private stopTimer(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private async handlePhaseComplete(): Promise<void> {
    const completedPhase = this.session.phase;
    this.triggerVibration();
    this.phaseCompleteListener?.(completedPhase);

    if (completedPhase === 'focus') {
      this.session.completedInCycle++;
      this.session.todayCompletedCount++;
      await this.saveTodayStats();

      if (this.session.completedInCycle % this.config.longBreakInterval === 0) {
        this.session.phase = 'longBreak';
        this.session.remainingSeconds = this.config.longBreakMinutes * 60;
      } else {
        this.session.phase = 'shortBreak';
        this.session.remainingSeconds = this.config.shortBreakMinutes * 60;
      }
    } else {
      this.session.phase = 'focus';
      this.session.remainingSeconds = this.config.focusMinutes * 60;
    }
    this.notifySession();
  }

  private triggerVibration(): void {
    try {
      vibrator.startVibration({
        type: 'time',
        duration: 300
      }, { id: 0, usage: 'alarm' });
    } catch (error) {
      hilog.warn(DOMAIN, TAG, 'Vibration failed: %{public}s', JSON.stringify(error));
    }
  }

  private notifySession(): void {
    this.sessionListener?.(cloneSession(this.session));
  }

  private async loadTodayStats(): Promise<void> {
    const today = new Date().toDateString();
    const savedDate = await this.storageService.getString('pomodoro_stats_date', '');
    if (savedDate === today) {
      this.session.todayCompletedCount =
        await this.storageService.getNumber(AppConstants.KEY_POMODORO_STATS, 0);
    } else {
      this.session.todayCompletedCount = 0;
      await this.storageService.setString('pomodoro_stats_date', today);
      await this.storageService.setNumber(AppConstants.KEY_POMODORO_STATS, 0);
    }
    this.lastStatsDate = today;
  }

  private async saveTodayStats(): Promise<void> {
    const today = new Date().toDateString();
    if (this.lastStatsDate !== today) {
      this.session.todayCompletedCount = 1;
      this.lastStatsDate = today;
    }
    await this.storageService.setString('pomodoro_stats_date', today);
    await this.storageService.setNumber(AppConstants.KEY_POMODORO_STATS, this.session.todayCompletedCount);
  }
}
