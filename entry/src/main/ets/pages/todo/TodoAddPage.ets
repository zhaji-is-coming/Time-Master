import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { TodoService } from '../../services/data/TodoService';
import { StorageService } from '../../services/storage/StorageService';

@Entry
@Component
struct TodoAddPage {
  @State private title: string = '';
  private todoService: TodoService = TodoService.getInstance();
  private storageService: StorageService = StorageService.getInstance();

  async aboutToAppear(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    await this.storageService.init(context);
  }

  private async handleSave(): Promise<void> {
    const result = await this.todoService.add(this.title);
    if (result === null) {
      promptAction.showToast({ message: '请输入待办内容', duration: 2000 });
      return;
    }
    router.back();
  }

  build() {
    Column() {
      Text('添加待办')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 16, bottom: 16 })

      TextInput({ placeholder: '输入待办事项', text: this.title })
        .width('90%')
        .height(44)
        .fontSize(16)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .onChange((value: string) => {
          this.title = value;
        })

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
