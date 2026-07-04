import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { PomodoroPhase, PomodoroSession } from '../../models/PomodoroState';
import { PomodoroService } from '../../services/data/PomodoroService';
import { StorageService } from '../../services/storage/StorageService';
import { CountdownRing } from '../../components/business/CountdownRing';

@Component
export struct PomodoroPage {
  @State private session: PomodoroSession = PomodoroService.getInstance().getSession();
  @State private progress: number = 0;
  @State private remainingText: string = '25:00';
  @State private phaseLabel: string = '专注';
  private pomodoroService: PomodoroService = PomodoroService.getInstance();
  private storageService: StorageService = StorageService.getInstance();

  async aboutToAppear(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    await this.storageService.init(context);
    await this.pomodoroService.load();
    this.pomodoroService.setSessionListener((session: PomodoroSession) => {
      this.updateUI(session);
    });
    this.pomodoroService.setPhaseCompleteListener((phase: PomodoroPhase) => {
      this.showPhaseCompleteToast(phase);
    });
    this.updateUI(this.pomodoroService.getSession());
  }

  aboutToDisappear(): void {
    this.pomodoroService.setSessionListener(null);
    this.pomodoroService.setPhaseCompleteListener(null);
    this.pomodoroService.destroy();
  }

  private updateUI(session: PomodoroSession): void {
    this.session = session;
    this.remainingText = this.formatTime(session.remainingSeconds);
    this.phaseLabel = this.getPhaseLabel(session.phase);
    const totalSeconds = this.getTotalSecondsForPhase(session.phase);
    if (totalSeconds > 0 && session.phase !== 'idle') {
      this.progress = ((totalSeconds - session.remainingSeconds) / totalSeconds) * 100;
    } else {
      this.progress = 0;
    }
  }

  private getTotalSecondsForPhase(phase: PomodoroPhase): number {
    const config = this.pomodoroService.getConfig();
    switch (phase) {
      case 'focus':
        return config.focusMinutes * 60;
      case 'shortBreak':
        return config.shortBreakMinutes * 60;
      case 'longBreak':
        return config.longBreakMinutes * 60;
      default:
        return config.focusMinutes * 60;
    }
  }

  private getPhaseLabel(phase: PomodoroPhase): string {
    switch (phase) {
      case 'focus':
        return '专注中';
      case 'shortBreak':
        return '短休息';
      case 'longBreak':
        return '长休息';
      default:
        return '准备专注';
    }
  }

  private formatTime(seconds: number): string {
    const mins = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }

  private showPhaseCompleteToast(phase: PomodoroPhase): void {
    let message = '阶段完成';
    if (phase === 'focus') {
      message = '专注完成，休息一下';
    } else if (phase === 'shortBreak' || phase === 'longBreak') {
      message = '休息结束，继续专注';
    }
    promptAction.showToast({ message: message, duration: 2000 });
  }

  private navigateToSettings(): void {
    router.pushUrl({ url: 'pages/pomodoro/PomodoroSettingsPage' });
  }

  build() {
    Column() {
      Row() {
        Text('番茄时钟')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)

        Button('设置')
          .fontSize(12)
          .height(32)
          .backgroundColor('#EEEEEE')
          .fontColor('#333333')
          .onClick(() => {
            this.navigateToSettings();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

      CountdownRing({
        progress: this.progress,
        remainingText: this.remainingText,
        phaseLabel: this.phaseLabel
      })
        .margin({ top: 16 })

      Text(`今日完成 ${this.session.todayCompletedCount} 个番茄`)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 12 })

      Row() {
        if (!this.session.isRunning) {
          Button(this.session.phase === 'idle' ? '开始' : '继续')
            .layoutWeight(1)
            .height(44)
            .backgroundColor('#4CAF50')
            .fontColor(Color.White)
            .onClick(() => {
              this.pomodoroService.start();
            })
        } else {
          Button('暂停')
            .layoutWeight(1)
            .height(44)
            .backgroundColor('#FF9800')
            .fontColor(Color.White)
            .onClick(() => {
              this.pomodoroService.pause();
            })
        }

        Button('重置')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#EEEEEE')
          .fontColor('#333333')
          .margin({ left: 8 })
          .onClick(() => {
            this.pomodoroService.reset();
          })
      }
      .width('90%')
      .margin({ top: 24 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .alignItems(HorizontalAlign.Center)
  }
}
