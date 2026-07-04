import { ImportantItem } from '../../models/ImportantItem';
import { DateUtils } from '../../common/utils/DateUtils';

@Component
export struct ImportantCard {
  item: ImportantItem = {
    id: '',
    title: '',
    targetDate: '',
    pinned: false,
    createdAt: 0
  };
  onTap?: (item: ImportantItem) => void;
  onTogglePin?: (id: string) => void;
  onDelete?: (id: string) => void;

  private getDaysRemaining(): number {
    return DateUtils.diffInDays(new Date(), DateUtils.parseDate(this.item.targetDate));
  }

  private getCountdownColor(): string {
    const days = this.getDaysRemaining();
    if (days < 0) {
      return '#E53935';
    }
    if (days === 0) {
      return '#FF9800';
    }
    if (days <= 7) {
      return '#FF9800';
    }
    return '#333333';
  }

  build() {
    Column() {
      Row() {
        if (this.item.pinned) {
          Text('★')
            .fontSize(14)
            .fontColor('#FFB300')
            .margin({ right: 4 })
        }

        Text(this.item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
      }
      .width('100%')

      Text(DateUtils.formatCountdown(this.getDaysRemaining()))
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.getCountdownColor())
        .margin({ top: 6 })

      Text(this.item.targetDate)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 2 })

      if (this.item.note && this.item.note.length > 0) {
        Text(this.item.note)
          .fontSize(12)
          .fontColor('#666666')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })
      }

      Row() {
        Button(this.item.pinned ? '取消置顶' : '置顶')
          .fontSize(12)
          .height(32)
          .backgroundColor('#EEEEEE')
          .fontColor('#333333')
          .onClick(() => {
            this.onTogglePin?.(this.item.id);
          })

        Button('删除')
          .fontSize(12)
          .height(32)
          .backgroundColor('#FFEBEE')
          .fontColor('#E53935')
          .margin({ left: 8 })
          .onClick(() => {
            this.onDelete?.(this.item.id);
          })
      }
      .margin({ top: 8 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#F5F5F5')
    .borderRadius(10)
    .margin({ bottom: 8 })
    .onClick(() => {
      this.onTap?.(this.item);
    })
  }
}
