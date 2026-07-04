import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { DEFAULT_POMODORO_CONFIG, PomodoroConfig } from '../../models/PomodoroState';
import { PomodoroService } from '../../services/data/PomodoroService';
import { StorageService } from '../../services/storage/StorageService';

@Entry
@Component
struct PomodoroSettingsPage {
  @State private focusMinutes: number = DEFAULT_POMODORO_CONFIG.focusMinutes;
  @State private shortBreakMinutes: number = DEFAULT_POMODORO_CONFIG.shortBreakMinutes;
  @State private longBreakMinutes: number = DEFAULT_POMODORO_CONFIG.longBreakMinutes;
  @State private longBreakInterval: number = DEFAULT_POMODORO_CONFIG.longBreakInterval;
  private pomodoroService: PomodoroService = PomodoroService.getInstance();
  private storageService: StorageService = StorageService.getInstance();

  async aboutToAppear(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    await this.storageService.init(context);
    await this.pomodoroService.load();
    const config = this.pomodoroService.getConfig();
    this.focusMinutes = config.focusMinutes;
    this.shortBreakMinutes = config.shortBreakMinutes;
    this.longBreakMinutes = config.longBreakMinutes;
    this.longBreakInterval = config.longBreakInterval;
  }

  private async handleSave(): Promise<void> {
    const config: PomodoroConfig = {
      focusMinutes: this.focusMinutes,
      shortBreakMinutes: this.shortBreakMinutes,
      longBreakMinutes: this.longBreakMinutes,
      longBreakInterval: this.longBreakInterval
    };
    await this.pomodoroService.saveConfig(config);
    promptAction.showToast({ message: '设置已保存', duration: 2000 });
    router.back();
  }

  @Builder
  private buildStepper(label: string, value: number, min: number, max: number, step: number,
    onChange: (val: number) => void) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#333333')
        .layoutWeight(1)

      Button('-')
        .width(36)
        .height(36)
        .fontSize(18)
        .backgroundColor('#EEEEEE')
        .fontColor('#333333')
        .enabled(value > min)
        .onClick(() => {
          onChange(Math.max(min, value - step));
        })

      Text(`${value}`)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .width(40)
        .textAlign(TextAlign.Center)

      Button('+')
        .width(36)
        .height(36)
        .fontSize(18)
        .backgroundColor('#EEEEEE')
        .fontColor('#333333')
        .enabled(value < max)
        .onClick(() => {
          onChange(Math.min(max, value + step));
        })
    }
    .width('90%')
    .margin({ top: 12 })
  }

  build() {
    Column() {
      Text('番茄设置')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16, bottom: 8 })

      this.buildStepper('专注(分钟)', this.focusMinutes, 5, 90, 5, (val: number) => {
        this.focusMinutes = val;
      })
      this.buildStepper('短休息(分钟)', this.shortBreakMinutes, 1, 15, 1, (val: number) => {
        this.shortBreakMinutes = val;
      })
      this.buildStepper('长休息(分钟)', this.longBreakMinutes, 5, 30, 5, (val: number) => {
        this.longBreakMinutes = val;
      })
      this.buildStepper('长休息间隔(个)', this.longBreakInterval, 2, 8, 1, (val: number) => {
        this.longBreakInterval = val;
      })

      Row() {
        Button('预设 25/5')
          .layoutWeight(1)
          .height(36)
          .fontSize(12)
          .backgroundColor('#E8F5E9')
          .fontColor('#4CAF50')
          .onClick(() => {
            this.focusMinutes = 25;
            this.shortBreakMinutes = 5;
            this.longBreakMinutes = 15;
            this.longBreakInterval = 4;
          })

        Button('预设 30/10')
          .layoutWeight(1)
          .height(36)
          .fontSize(12)
          .backgroundColor('#E8F5E9')
          .fontColor('#4CAF50')
          .margin({ left: 8 })
          .onClick(() => {
            this.focusMinutes = 30;
            this.shortBreakMinutes = 10;
            this.longBreakMinutes = 20;
            this.longBreakInterval = 4;
          })
      }
      .width('90%')
      .margin({ top: 16 })

      Row() {
        Button('取消')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#EEEEEE')
          .fontColor('#333333')
          .onClick(() => {
            router.back();
          })

        Button('保存')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#4CAF50')
          .fontColor(Color.White)
          .margin({ left: 12 })
          .onClick(() => {
            this.handleSave();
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
