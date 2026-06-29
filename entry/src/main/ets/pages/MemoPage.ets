import memoViewModel, { Memo } from '../viewmodel/MemoViewModel';
import { common } from '@kit.AbilityKit';

@Component
export struct MemoPage {
  @State memos: Memo[] = [];
  @State isLoading: boolean = true;
  @State showDialog: boolean = false;
  @State dialogMode: string = 'add';
  @State editingMemo: Memo = new Memo();
  @State formTitle: string = '';
  @State formContent: string = '';

  async loadData() {
    let context = getContext(this) as common.UIAbilityContext;
    await memoViewModel.initDatabase(context);
    this.memos = await memoViewModel.loadAll();
    this.isLoading = false;
  }

  aboutToAppear() {
    this.loadData();
  }

  onPageShow() {
    this.loadData();
  }

  formatDate(isoStr: string): string {
    if (isoStr.length < 10) return isoStr;
    return isoStr.substring(0, 10);
  }

  openAddDialog() {
    this.dialogMode = 'add';
    this.formTitle = '';
    this.formContent = '';
    this.showDialog = true;
  }

  openEditDialog(memo: Memo) {
    this.dialogMode = 'edit';
    this.editingMemo = memo;
    this.formTitle = memo.title;
    this.formContent = memo.content;
    this.showDialog = true;
  }

  async saveMemo() {
    if (this.formTitle.trim().length === 0) return;
    if (this.dialogMode === 'add') {
      let memo = new Memo();
      memo.title = this.formTitle;
      memo.content = this.formContent;
      await memoViewModel.insert(memo);
    } else {
      this.editingMemo.title = this.formTitle;
      this.editingMemo.content = this.formContent;
      await memoViewModel.update(this.editingMemo);
    }
    this.showDialog = false;
    this.memos = await memoViewModel.loadAll();
  }

  async deleteMemo() {
    this.showDialog = false;
    await memoViewModel.deleteById(this.editingMemo.id);
    this.memos = await memoViewModel.loadAll();
  }

  getContentPreview(content: string): string {
    if (content.length <= 20) return content;
    return content.substring(0, 20) + '...';
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        Row() {
          Text('📝 备忘录')
            .fontSize(22)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Medium)

          Blank()

          Button('＋')
            .fontSize(22)
            .backgroundColor('transparent')
            .fontColor(Color.White)
            .onClick(() => { this.openAddDialog(); })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#66BB6A', 0.0], ['#81C784', 0.5], ['#A5D6A7', 1.0]]
        })

        // 内容区
        if (this.isLoading) {
          Column() {
            LoadingProgress().width(40).height(40).color('#66BB6A')
            Text('加载备忘录...').fontSize(14).fontColor('#999999').margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.memos.length === 0) {
          Column() {
            Text('📝').fontSize(64).margin({ bottom: 12 })
            Text('还没有备忘录').fontSize(18).fontColor('#999999')
            Text('点击 ＋ 添加吧~').fontSize(14).fontColor('#CCCCCC').margin({ top: 6 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#F5F5F5')
        } else {
          // 卡片列表
          Scroll() {
            Column() {
              ForEach(this.memos, (memo: Memo, index: number) => {
                Column() {
                  Row() {
                    Text('📌').fontSize(16).margin({ right: 8 })
                    Column() {
                      Text(memo.title)
                        .fontSize(15)
                        .fontColor('#333333')
                        .fontWeight(FontWeight.Medium)
                        .maxLines(1)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(this.getContentPreview(memo.content))
                        .fontSize(12)
                        .fontColor('#999999')
                        .maxLines(1)
                        .margin({ top: 4 })
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)

                    Text(this.formatDate(memo.createdAt))
                      .fontSize(11)
                      .fontColor('#CCCCCC')
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                }
                .width('100%')
                .backgroundColor(Color.White)
                .borderRadius(12)
                .padding(16)
                .margin({ left: 16, right: 16, top: index === 0 ? 12 : 6, bottom: 6 })
                .onClick(() => { this.openEditDialog(memo); })
              }, (memo: Memo) => memo.id.toString())
            }
            .width('100%')
          }
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
          .backgroundColor('#F5F5F5')
        }
      }
      .width('100%')
      .height('100%')

      // 弹窗
      if (this.showDialog) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#000000')
          .opacity(0.4)
          .onClick(() => { this.showDialog = false; })

        Column() {
          Text(this.dialogMode === 'add' ? '添加备忘录' : '编辑备忘录')
            .fontSize(18)
            .fontColor('#333333')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 16 })

          Text('标题').fontSize(13).fontColor('#666666').alignSelf(ItemAlign.Start).margin({ bottom: 4 })
          TextInput({ text: this.formTitle, placeholder: '输入标题' })
            .fontSize(14)
            .width('100%')
            .margin({ bottom: 12 })
            .onChange((value: string) => { this.formTitle = value; })

          Text('内容').fontSize(13).fontColor('#666666').alignSelf(ItemAlign.Start).margin({ bottom: 4 })
          TextInput({ text: this.formContent, placeholder: '输入内容' })
            .fontSize(14)
            .width('100%')
            .height(100)
            .margin({ bottom: 16 })
            .onChange((value: string) => { this.formContent = value; })

          Row() {
            if (this.dialogMode === 'edit') {
              Button('删除')
                .fontSize(14)
                .backgroundColor('#FF5252')
                .fontColor(Color.White)
                .borderRadius(8)
                .padding({ left: 20, right: 20 })
                .onClick(() => {
                  AlertDialog.show({
                    title: '确认删除',
                    message: `确定要删除"${this.formTitle}"吗？`,
                    primaryButton: { value: '确定', action: () => { this.deleteMemo(); } },
                    secondaryButton: { value: '取消', action: () => {} }
                  })
                })
            }
            Blank()
            Button('取消')
              .fontSize(14)
              .backgroundColor('#F5F5F5')
              .fontColor('#666666')
              .borderRadius(8)
              .padding({ left: 20, right: 20 })
              .margin({ right: 8 })
              .onClick(() => { this.showDialog = false; })
            Button('保存')
              .fontSize(14)
              .backgroundColor('#66BB6A')
              .fontColor(Color.White)
              .borderRadius(8)
              .padding({ left: 20, right: 20 })
              .onClick(() => { this.saveMemo(); })
          }
          .width('100%')
        }
        .width('88%')
        .backgroundColor(Color.White)
        .borderRadius(16)
        .padding(20)
      }
    }
    .width('100%')
    .height('100%')
  }
}
