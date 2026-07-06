import { TodoPage } from './todo/TodoPage';
import { PomodoroPage } from './pomodoro/PomodoroPage';
import { ImportantPage } from './important/ImportantPage';
import { AppConstants } from '../common/constants/AppConstants';

@Entry
@Component
struct Index {
  @State private currentIndex: number = 0;
  @State private refreshFlag: number = 0;

  build() {
    Column() {
      // 顶部标题栏
      Row() {
        Text(AppConstants.APP_NAME)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor('#FFFFFF')

      // 内容区域
      Tabs({ barPosition: BarPosition.End }) {
        TabContent() {
          TodoPage()
        }
        .tabBar('待办')

        TabContent() {
          PomodoroPage()
        }
        .tabBar('番茄')

        TabContent() {
          ImportantPage({ refreshFlag: this.refreshFlag })
        }
        .tabBar('重要')
      }
      .barHeight(56)
      .barBackgroundColor('#FFFFFF')
      .barMode(BarMode.Fixed)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
