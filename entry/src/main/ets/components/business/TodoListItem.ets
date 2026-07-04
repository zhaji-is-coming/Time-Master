import { TodoItem } from '../../models/TodoItem';
import { AppConstants } from '../../common/constants/AppConstants';

@Component
export struct TodoListItem {
  item: TodoItem = { id: '', title: '', createdAt: 0 };
  onDelete?: (id: string) => void;

  @State private isAnimating: boolean = false;
  @State private isRemoving: boolean = false;
  @State private strikeProgress: number = 0;
  @State private itemOpacity: number = 1;

  private handleComplete(): void {
    if (this.isAnimating || this.isRemoving) {
      return;
    }
    this.isAnimating = true;
    animateTo({
      duration: AppConstants.STRIKE_ANIMATION_MS,
      curve: Curve.EaseOut,
      onFinish: () => {
        this.isAnimating = false;
        this.isRemoving = true;
        animateTo({
          duration: AppConstants.FADE_OUT_MS,
          curve: Curve.EaseIn,
          onFinish: () => {
            this.onDelete?.(this.item.id);
          }
        }, () => {
          this.itemOpacity = 0;
        });
      }
    }, () => {
      this.strikeProgress = 1;
    });
  }

  build() {
    Row() {
      Checkbox()
        .select(false)
        .selectedColor('#4CAF50')
        .width(28)
        .height(28)
        .enabled(!this.isAnimating && !this.isRemoving)
        .onChange((checked: boolean) => {
          if (checked) {
            this.handleComplete();
          }
        })

      Stack({ alignContent: Alignment.Center }) {
        Text(this.item.title)
          .fontSize(16)
          .fontColor(this.isAnimating ? '#999999' : '#333333')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row()
          .width(`${this.strikeProgress * 100}%`)
          .height(2)
          .backgroundColor('#888888')
          .borderRadius(1)
      }
      .layoutWeight(1)
      .margin({ left: 8 })
      .height(40)
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 8, bottom: 8 })
    .backgroundColor('#F5F5F5')
    .borderRadius(8)
    .opacity(this.itemOpacity)
    .margin({ bottom: 8 })
  }
}
