import { common } from '@kit.AbilityKit';
import router from '@ohos.router';
import { TodoItem } from '../../models/TodoItem';
import { TodoService } from '../../services/data/TodoService';
import { StorageService } from '../../services/storage/StorageService';
import { TodoListItem } from '../../components/business/TodoListItem';

@Component
export struct TodoPage {
  @State private todos: TodoItem[] = [];
  @State private isLoading: boolean = true;
  private todoService: TodoService = TodoService.getInstance();
  private storageService: StorageService = StorageService.getInstance();

  async aboutToAppear(): Promise<void> {
    const context = getContext(this) as common.UIAbilityContext;
    await this.storageService.init(context);
    await this.loadTodos();
  }

  private async loadTodos(): Promise<void> {
    this.isLoading = true;
    this.todos = await this.todoService.getAll();
    this.isLoading = false;
  }

  private handleDelete = async (id: string): Promise<void> => {
    // 先更新UI，提升用户体验
    const previousTodos = this.todos;
    this.todos = this.todos.filter((item: TodoItem) => item.id !== id);
    
    try {
      // 再删除存储数据
      await this.todoService.delete(id);
    } catch (error) {
      // 如果删除失败，恢复UI状态
      this.todos = previousTodos;
    }
  };

  private navigateToAdd(): void {
    router.pushUrl({ url: 'pages/todo/TodoAddPage' });
  }

  onPageShow(): void {
    this.loadTodos();
  }

  build() {
    Column() {
      Row() {
        Text('Todo')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)

        Button('+')
          .width(40)
          .height(40)
          .fontSize(20)
          .backgroundColor('#4CAF50')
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
      } else if (this.todos.length === 0) {
        Column() {
          Text('暂无待办')
            .fontSize(14)
            .fontColor('#999999')
          Text('点击 + 添加')
            .fontSize(12)
            .fontColor('#BBBBBB')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List() {
          ForEach(this.todos, (item: TodoItem) => {
            ListItem() {
              TodoListItem({
                item: item,
                onDelete: (id: string) => {
                  this.handleDelete(id);
                }
              })
            }
          }, (item: TodoItem) => item.id)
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
