import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { ImportantItem } from '../../models/ImportantItem';
import { DateUtils } from '../../common/utils/DateUtils';
import { ImportantService } from '../../services/data/ImportantService';
import { StorageService } from '../../services/storage/StorageService';

interface EditParams {
  id?: string;
  title?: string;
  targetDate?: string;
  note?: string;
  pinned?: boolean;
}

@Entry
@Component
struct ImportantEditPage {
  @State private title: string = '';
  @State private note: string = '';
  @State private targetDate: string = DateUtils.formatDate(DateUtils.addDays(new Date(), 7));
  @State private isEdit: boolean = false;
  @State private editId: string = '';
  @State private isPinned: boolean = false;
  private importantService: ImportantService = ImportantService.getInstance();
  private storageService: StorageService = StorageService.getInstance();
  private selectedDate: Date = DateUtils.addDays(new Date(), 7);

  async aboutToAppear(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    await this.storageService.init(context);
    const params = router.getParams() as EditParams;
    if (params && params.id) {
      this.isEdit = true;
      this.editId = params.id;
      this.title = params.title ?? '';
      this.note = params.note ?? '';
      this.targetDate = params.targetDate ?? this.targetDate;
      this.isPinned = params.pinned ?? false;
      this.selectedDate = DateUtils.parseDate(this.targetDate);
    }
  }

  private async handleSave(): Promise<void> {
    if (this.title.trim().length === 0) {
      promptAction.showToast({ message: '请输入事项标题', duration: 2000 });
      return;
    }
    if (this.isEdit) {
      const item: ImportantItem = {
        id: this.editId,
        title: this.title.trim(),
        targetDate: this.targetDate,
        note: this.note.trim(),
        pinned: this.isPinned,
        createdAt: Date.now()
      };
      await this.importantService.update(item);
    } else {
      const result = await this.importantService.add(this.title, this.targetDate, this.note);
      if (result === null) {
        promptAction.showToast({ message: '保存失败', duration: 2000 });
        return;
      }
    }
    router.back();
  }

  build() {
    Column() {
      Text(this.isEdit ? '编辑事项' : '添加事项')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .margin({ top: 12, bottom: 12 })

      TextInput({ placeholder: '事项标题', text: this.title })
        .width('90%')
        .height(40)
        .fontSize(16)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .onChange((value: string) => {
          this.title = value;
        })

      Text('目标日期')
        .fontSize(14)
        .fontColor('#666666')
        .width('90%')
        .margin({ top: 12 })

      DatePicker({
        start: new Date('2020-01-01'),
        end: new Date('2035-12-31'),
        selected: this.selectedDate
      })
        .width('90%')
        .margin({ top: 4 })
        .onChange((value: DatePickerResult) => {
          const month = value.month !== undefined ? value.month + 1 : 1;
          const day = value.day ?? 1;
          const year = value.year ?? 2026;
          this.targetDate = `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
          this.selectedDate = DateUtils.parseDate(this.targetDate);
        })

      Text(this.targetDate)
        .fontSize(12)
        .fontColor('#999999')
        .margin({ top: 4 })

      TextInput({ placeholder: '备注（可选）', text: this.note })
        .width('90%')
        .height(40)
        .fontSize(14)
        .backgroundColor('#F5F5F5')
        .borderRadius(8)
        .margin({ top: 12 })
        .onChange((value: string) => {
          this.note = value;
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
          .backgroundColor('#FF9800')
          .fontColor(Color.White)
          .margin({ left: 12 })
          .onClick(() => {
            this.handleSave();
          })
      }
      .width('90%')
      .margin({ top: 20 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
    .alignItems(HorizontalAlign.Center)
  }
}
