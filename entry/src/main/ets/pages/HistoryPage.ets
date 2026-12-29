import { CodeStorage } from '../common/services/CodeStorage';
import { CodeSnippet } from '../common/models/Types';
import { router } from '@kit.ArkUI';

@Entry
@Component
struct HistoryPage {
  @State snippets: CodeSnippet[] = [];
  private storage = CodeStorage.getInstance();

  async aboutToAppear() {
    await this.loadSnippets();
  }

  async loadSnippets() {
    this.snippets = await this.storage.getAllSnippets();
  }

  async deleteSnippet(id: string): Promise<void> {
    await this.storage.deleteSnippet(id);
    this.snippets = this.snippets.filter((snippet: CodeSnippet): boolean => snippet.id !== id);
  }

  openSnippet(snippet: CodeSnippet) {
    router.back({
      url: 'pages/Index',
      params: {
        codeContent: snippet.content,
        snippetId: snippet.id,
        snippetTitle: snippet.title
      }
    });
  }

  formatDate(timestamp: number): string {
    const date = new Date(timestamp);
    return `${date.getMonth() + 1}/${date.getDate()} ${date.getHours()}:${date.getMinutes()
      .toString()
      .padStart(2, '0')}`;
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontSize(24)
          .onClick(() => router.back())
        Text('历史记录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        Blank().width(40)
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#007DFF')

      if (this.snippets.length === 0) {
        Column() {
          Text('暂无保存的代码')
            .fontSize(16)
            .fontColor('#999')
          Text('在编辑器中点击"保存"后，这里会显示记录')
            .fontSize(14)
            .fontColor('#BBB')
            .margin({ top: 8 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 1 }) {
          Repeat<CodeSnippet>(this.snippets).each((row: RepeatItem<CodeSnippet>) => {
            ListItem() {
              Row() {
                Column() {
                  Text(row.item.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(this.formatDate(row.item.updateTime))
                    .fontSize(12)
                    .fontColor('#888')
                    .margin({ top: 4 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Button('删除')
                  .backgroundColor(Color.Red)
                  .height(32)
                  .onClick(() => this.deleteSnippet(row.item.id))
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#2D2D2D')
              .borderRadius(8)
            }
            .onClick(() => this.openSnippet(row.item))
          })
            .key((snippet: CodeSnippet): string => snippet.id)
            .virtualScroll()
        }
        .layoutWeight(1)
        .padding(12)
      }
    }
    .height('100%')
    .width('100%')
    .backgroundColor('#1E1E1E')
  }
}
