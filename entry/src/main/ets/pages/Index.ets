import { CodeStorage } from '../common/services/CodeStorage';
import { CodeSnippet } from '../common/models/Types';
import { router } from '@kit.ArkUI';

@CustomDialog
struct NewFileDialog {
  controller?: CustomDialogController
  onConfirm?: (fileName: string) => void

  @State private fileName: string = ''

  build() {
    Column() {
      Text('新建文件')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#D4D4D4')
      TextInput({ placeholder: '请输入文件名', text: this.fileName })
        .onChange((value: string): void => { this.fileName = value })
        .height(44)
        .margin({ top: 16 })
        .backgroundColor('#2D2D2D')
        .fontColor('#D4D4D4')
        .placeholderColor('#888')
      Row() {
        Button('取消')
          .backgroundColor('#555')
          .onClick((): void => { this.controller?.close() })
        Button('创建')
          .backgroundColor('#007DFF')
          .onClick((): void => {
            this.onConfirm?.(this.fileName || '未命名代码')
            this.controller?.close()
          })
      }
      .margin({ top: 24 })
      .justifyContent(FlexAlign.SpaceAround)
      .width('100%')
    }
    .padding(24)
    .backgroundColor('#1E1E1E')
    .borderRadius(12)
  }
}

interface MenuItemData {
  value: string;
  action: () => void;
}

@Entry
@Component
struct Index {
  @State code: string = '// 在这里写你的代码';
  @State fileName: string = '未命名';
  @State recentMenuItems: MenuItemData[] = [];
  private currentId: string = '';
  private storage = CodeStorage.getInstance();

  dialogController: CustomDialogController = new CustomDialogController({
    builder: NewFileDialog({
      onConfirm: (fileName: string): void => {
        this.handleNewFile(fileName)
      }
    }),
    autoCancel: true,
    customStyle: true
  })

  async aboutToAppear(): Promise<void> {
    await this.storage.init(getContext());

    const params = router.getParams() as Record<string, string>;
    if (params && params['codeContent']) {
      this.code = params['codeContent'];
      this.currentId = params['snippetId'] || '';
      this.fileName = params['snippetTitle'] || '未命名';
    } else {
      await this.loadLastSnippet();
    }
    await this.refreshRecentSnippets();
  }

  async loadLastSnippet(): Promise<void> {
    const snippets = await this.storage.getAllSnippets();
    if (snippets.length > 0) {
      this.code = snippets[0].content;
      this.currentId = snippets[0].id;
      this.fileName = snippets[0].title;
    }
  }

  async refreshRecentSnippets(): Promise<void> {
    const all = await this.storage.getAllSnippets();
    const recent = all.slice(0, 10);
    const items: MenuItemData[] = [];
    if (recent.length === 0) {
      items.push({ value: '无最近文件', action: (): void => {} });
    } else {
      for (const s of recent) {
        items.push({ value: s.title, action: (): void => { this.openRecentFile(s); } });
      }
    }
    this.recentMenuItems = items;
  }

  async openRecentFile(snippet: CodeSnippet): Promise<void> {
    if (this.code && this.code !== '// 在这里写你的代码' && this.code !== `// ${this.fileName}`) {
      await this.saveCurrentCode();
    }
    this.code = snippet.content;
    this.currentId = snippet.id;
    this.fileName = snippet.title;
  }

  async saveCurrentCode(): Promise<void> {
    const firstLine = this.code.split('\n')[0].replace(/^\/\/\s*/, '').substring(0, 30);
    const snippet: CodeSnippet = {
      id: this.currentId || Date.now().toString(),
      title: firstLine || '未命名代码',
      content: this.code,
      createTime: this.currentId ? 0 : Date.now(),
      updateTime: Date.now()
    };
    await this.storage.saveSnippet(snippet);
    this.currentId = snippet.id;
    this.fileName = snippet.title;
    await this.refreshRecentSnippets();
    const promptAction = this.getUIContext().getPromptAction();
    await promptAction.showToast({ message: '保存成功' });
  }

  async handleNewFile(fileName: string): Promise<void> {
    if (this.code && this.code !== '// 在这里写你的代码') {
      await this.saveCurrentCode();
    }
    this.code = `// ${fileName}`;
    this.fileName = fileName;
    this.currentId = '';
    await this.refreshRecentSnippets();
  }

  goToHistory(): void {
    router.pushUrl({ url: 'pages/HistoryPage' });
  }

  getFileMenuItems(): MenuItemData[] {
    return [
      { value: '新建', action: (): void => { this.dialogController.open(); } },
      { value: '历史', action: (): void => { this.goToHistory(); } },
      { value: '保存', action: (): void => { this.saveCurrentCode(); } },
      { value: '清空', action: (): void => { this.code = '// 在这里写你的代码'; this.fileName = '未命名'; this.currentId = ''; } }
    ];
  }

  build() {
    Column() {
      Row() {
        Button(this.fileName)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .backgroundColor(Color.Transparent)
          .fontColor(Color.White)
          .padding(0)
          .height(28)
          .constraintSize({ maxWidth: '55%' })
          .bindMenu(this.recentMenuItems)
        Blank()
        Button('运行')
          .backgroundColor(Color.Transparent)
          .fontSize(16)
          .margin({ right: 8 })
          .onClick((): void => {
            const promptAction = this.getUIContext().getPromptAction();
            promptAction.showToast({ message: '运行功能开发中' });
          })
        Button('文件')
          .backgroundColor(Color.Transparent)
          .fontSize(16)
          .margin({ right: 8 })
          .bindMenu(this.getFileMenuItems())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })
      .backgroundColor('#2D2D2D')

      Column() {
        TextArea({ text: this.code })
          .fontFamily('monospace')
          .fontSize(15)
          .lineHeight(22)
          .backgroundColor('#1E1E1E')
          .fontColor('#D4D4D4')
          .padding({ left: 16, right: 16, top: 12, bottom: 12 })
          .borderRadius(0)
          .onChange((value: string): void => {
            this.code = value;
          })
          .layoutWeight(1)

        Row() {
          Text(`${this.code.split('\n').length} 行`)
            .fontSize(12)
            .fontColor('#666')
          Text(`${this.code.length} 字符`)
            .fontSize(12)
            .fontColor('#666')
            .margin({ left: 16 })
          Blank()
          Text(this.currentId ? '已保存' : '未保存')
            .fontSize(12)
            .fontColor(this.currentId ? '#4CAF50' : '#FF9800')
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 6, bottom: 6 })
        .backgroundColor('#252526')
      }
      .layoutWeight(1)
      .margin({ left: 12, right: 12, bottom: 12 })
      .borderRadius(8)
      .clip(true)
      .borderWidth(1)
      .borderColor('#3C3C3C')

    }
    .height('100%')
    .width('100%')
    .backgroundColor('#1E1E1E')
  }
}
