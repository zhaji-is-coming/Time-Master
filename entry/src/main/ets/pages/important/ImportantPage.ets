import { common } from '@kit.AbilityKit';
import router from '@ohos.router';
import { ImportantItem } from '../../models/ImportantItem';
import { ImportantService } from '../../services/data/ImportantService';
import { StorageService } from '../../services/storage/StorageService';
import { ImportantCard } from '../../components/business/ImportantCard';

@Component
export struct ImportantPage {
  @Prop @Watch('onRefresh') refreshFlag: number = 0;
  @State private items: ImportantItem[] = [];
  @State private isLoading: boolean = true;
  private importantService: ImportantService = ImportantService.getInstance();
  private storageService: StorageService = StorageService.getInstance();

  async aboutToAppear(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    await this.storageService.init(context);
    await this.loadItems();
  }

  onRefresh(): void {
    this.loadItems();
  }

  private async loadItems(): Promise<void> {
    this.isLoading = true;
    this.items = await this.importantService.getSorted();
    this.isLoading = false;
  }

  private navigateToAdd(): void {
    router.pushUrl({ url: 'pages/important/ImportantEditPage' });
  }

  private navigateToEdit(item: ImportantItem): void {
    router.pushUrl({
      url: 'pages/important/ImportantEditPage',
      params: {
        id: item.id,
        title: item.title,
        targetDate: item.targetDate,
        note: item.note ?? '',
        pinned: item.pinned
      }
    });
  }

  private handleTogglePin = async (id: string): Promise<void> => {
    await this.importantService.togglePin(id);
    await this.loadItems();
  };

  private handleDelete = async (id: string): Promise<void> => {
    await this.importantService.delete(id);
    await this.loadItems();
  };

  build() {
    Column() {
      Row() {
        Text('重要的事情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)

        Button('+')
          .width(40)
          .height(40)
          .fontSize(20)
          .backgroundColor('#FF9800')
          .fontColor(Color.White)
          .borderRadius(20)
          .onClick(() => {
            this.navigateToAdd();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })

      if (this.isLoading) {
        Text('加载中...')
          .fontSize(14)
          .fontColor('#999999')
          .margin({ top: 20 })
      } else if (this.items.length === 0) {
        Column() {
          Text('暂无重要事项')
            .fontSize(14)
            .fontColor('#999999')
          Text('点击 + 添加中长期目标')
            .fontSize(12)
            .fontColor('#BBBBBB')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.items, (item: ImportantItem) => {
            ListItem() {
              ImportantCard({
                item: item,
                onTap: (selected: ImportantItem) => {
                  this.navigateToEdit(selected);
                },
                onTogglePin: (id: string) => {
                  this.handleTogglePin(id);
                },
                onDelete: (id: string) => {
                  this.handleDelete(id);
                }
              })
            }
          }, (item: ImportantItem) => item.id)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 12, right: 12 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFFFF')
  }
}
