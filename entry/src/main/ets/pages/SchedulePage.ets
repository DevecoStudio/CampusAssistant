import scheduleViewModel, { Course, ScheduleConfig } from '../viewmodel/ScheduleViewModel';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

@Component
export struct SchedulePage {
  @State courses: Course[] = [];
  @State config: ScheduleConfig = new ScheduleConfig();
  @State isLoading: boolean = true;
  @State showDialog: boolean = false;
  @State dialogMode: string = 'add';
  @State editingCourse: Course = new Course();
  @State formName: string = '';
  @State formLocation: string = '';
  @State formTeacher: string = '';
  @State formStartPeriod: number = 1;
  @State formEndPeriod: number = 2;
  @State formDayOfWeek: number = 1;

  async loadData() {
    let context = getContext(this) as common.UIAbilityContext;
    await scheduleViewModel.initDatabase(context);
    this.config = await scheduleViewModel.loadConfig();
    this.courses = await scheduleViewModel.loadCourses();
    this.isLoading = false;
  }

  aboutToAppear() {
    this.loadData();
  }

  onPageShow() {
    this.loadData();
  }

  getDayArray(): number[] {
    let result: number[] = [];
    for (let i = 1; i <= this.config.daysPerWeek; i++) {
      result.push(i);
    }
    return result;
  }

  getPeriodGroupArray(): number[] {
    let result: number[] = [];
    let groups = this.config.getPeriodGroups();
    for (let i = 0; i < groups; i++) {
      result.push(i);
    }
    return result;
  }

  getPeriodStart(groupIndex: number): number {
    return groupIndex * 2 + 1;
  }

  getCourseAt(dayOfWeek: number, periodStart: number): Course | null {
    for (let i = 0; i < this.courses.length; i++) {
      let c = this.courses[i];
      if (c.dayOfWeek === dayOfWeek && c.startPeriod <= periodStart && c.endPeriod >= periodStart) {
        return c;
      }
    }
    return null;
  }

  hasCourseAt(dayOfWeek: number, periodStart: number): boolean {
    return this.getCourseAt(dayOfWeek, periodStart) !== null;
  }

  getCourseNameAt(dayOfWeek: number, periodStart: number): string {
    let course = this.getCourseAt(dayOfWeek, periodStart);
    if (course !== null) {
      return course.name;
    }
    return '';
  }

  getCourseLocationAt(dayOfWeek: number, periodStart: number): string {
    let course = this.getCourseAt(dayOfWeek, periodStart);
    if (course !== null) {
      return course.location;
    }
    return '';
  }

  getCellBgColor(dayOfWeek: number, periodStart: number): string {
    let course = this.getCourseAt(dayOfWeek, periodStart);
    if (course !== null) {
      return course.color + '33';
    }
    return '#FFFFFF';
  }

  getPeriodEnd(groupIndex: number): number {
    let end = this.getPeriodStart(groupIndex) + 1;
    if (end > this.config.periodsPerDay) {
      end = this.config.periodsPerDay;
    }
    return end;
  }

  onCellClick(dayOfWeek: number, periodStart: number) {
    let course = this.getCourseAt(dayOfWeek, periodStart);
    if (course !== null) {
      this.openEditDialog(course);
    }
  }

  openAddDialog(dayOfWeek: number, periodStart: number) {
    this.dialogMode = 'add';
    this.formName = '';
    this.formLocation = '';
    this.formTeacher = '';
    this.formStartPeriod = periodStart;
    this.formEndPeriod = periodStart + 1;
    this.formDayOfWeek = dayOfWeek;
    this.showDialog = true;
  }

  openEditDialog(course: Course) {
    this.dialogMode = 'edit';
    this.editingCourse = course;
    this.formName = course.name;
    this.formLocation = course.location;
    this.formTeacher = course.teacher;
    this.formStartPeriod = course.startPeriod;
    this.formEndPeriod = course.endPeriod;
    this.formDayOfWeek = course.dayOfWeek;
    this.showDialog = true;
  }

  async saveCourse() {
    if (this.formName.trim().length === 0) return;

    if (this.dialogMode === 'add') {
      let course = new Course();
      course.name = this.formName;
      course.location = this.formLocation;
      course.teacher = this.formTeacher;
      course.startPeriod = this.formStartPeriod;
      course.endPeriod = this.formEndPeriod;
      course.dayOfWeek = this.formDayOfWeek;
      await scheduleViewModel.insertCourse(course);
    } else {
      this.editingCourse.name = this.formName;
      this.editingCourse.location = this.formLocation;
      this.editingCourse.teacher = this.formTeacher;
      this.editingCourse.startPeriod = this.formStartPeriod;
      this.editingCourse.endPeriod = this.formEndPeriod;
      this.editingCourse.dayOfWeek = this.formDayOfWeek;
      await scheduleViewModel.updateCourse(this.editingCourse);
    }
    this.showDialog = false;
    this.courses = await scheduleViewModel.loadCourses();
  }

  async deleteCourse() {
    this.showDialog = false;
    await scheduleViewModel.deleteCourse(this.editingCourse.id);
    this.courses = await scheduleViewModel.loadCourses();
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        Row() {
          Text('📅 课程表')
            .fontSize(22)
            .fontColor('#FFFFFF')
            .fontWeight(FontWeight.Medium)

          Blank()

          Button('⚙️')
            .fontSize(20)
            .backgroundColor('transparent')
            .fontColor(Color.White)
            .onClick(() => {
              router.pushUrl({ url: 'pages/ScheduleSettings' });
            })

          Button('＋')
            .fontSize(20)
            .backgroundColor('transparent')
            .fontColor(Color.White)
            .margin({ left: 8 })
            .onClick(() => {
              this.openAddDialog(1, 1);
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#66BB6A', 0.0], ['#81C784', 0.5], ['#A5D6A7', 1.0]]
        })

        // 内容区域
        if (this.isLoading) {
          Column() {
            LoadingProgress().width(40).height(40).color('#66BB6A')
            Text('加载课程数据...').fontSize(14).fontColor('#999999').margin({ top: 12 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.courses.length === 0) {
          Column() {
            Text('📅').fontSize(64).margin({ bottom: 12 })
            Text('还没有课程').fontSize(18).fontColor('#999999')
            Text('点击空白格子添加课程吧~').fontSize(14).fontColor('#CCCCCC').margin({ top: 6 })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#F5F5F5')
        } else {
          // 周视图表格
          Scroll() {
            Column() {
              // 表头：星期
              Row() {
                Blank().width(48)
                ForEach(this.getDayArray(), (day: number, dayIndex: number) => {
                  Text(scheduleViewModel.getDayName(day))
                    .fontSize(13)
                    .fontColor('#666666')
                    .fontWeight(FontWeight.Medium)
                    .layoutWeight(1)
                    .textAlign(TextAlign.Center)
                    .padding({ top: 8, bottom: 8 })
                }, (day: number) => day.toString())
              }
              .width('100%')
              .backgroundColor('#FAFAFA')
              .border({ width: { bottom: 1 }, color: '#EEEEEE' })

              // 节次行
              ForEach(this.getPeriodGroupArray(), (groupIndex: number) => {
                Row() {
                  // 节次标签
                  Column() {
                    Text(this.getPeriodStart(groupIndex).toString())
                      .fontSize(11)
                      .fontColor('#999999')
                    Text(this.getPeriodEnd(groupIndex).toString())
                      .fontSize(11)
                      .fontColor('#999999')
                  }
                  .width(48)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .height(72)
                  .border({ width: { right: 1, bottom: 1 }, color: '#EEEEEE' })

                  // 每天一格
                  ForEach(this.getDayArray(), (day: number, dayIndex: number) => {
                    if (this.hasCourseAt(day, this.getPeriodStart(groupIndex))) {
                      Column() {
                        Text(this.getCourseNameAt(day, this.getPeriodStart(groupIndex)))
                          .fontSize(11)
                          .fontColor('#333333')
                          .fontWeight(FontWeight.Medium)
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Text(this.getCourseLocationAt(day, this.getPeriodStart(groupIndex)))
                          .fontSize(9)
                          .fontColor('#666666')
                          .maxLines(1)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                          .margin({ top: 2 })
                      }
                      .layoutWeight(1)
                      .height(72)
                      .justifyContent(FlexAlign.Center)
                      .alignItems(HorizontalAlign.Center)
                      .backgroundColor(this.getCellBgColor(day, this.getPeriodStart(groupIndex)))
                      .border({ width: { right: 1, bottom: 1 }, color: '#EEEEEE' })
                      .onClick(() => {
                        this.onCellClick(day, this.getPeriodStart(groupIndex));
                      })
                    } else {
                      Column()
                        .layoutWeight(1)
                        .height(72)
                        .border({ width: { right: 1, bottom: 1 }, color: '#EEEEEE' })
                        .onClick(() => {
                          this.openAddDialog(day, this.getPeriodStart(groupIndex));
                        })
                    }
                  }, (day: number) => day.toString())
                }
                .width('100%')
              }, (groupIndex: number) => groupIndex.toString())
            }
            .width('100%')
          }
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
          .edgeEffect(EdgeEffect.None)
          .backgroundColor(Color.White)
        }
      }
      .width('100%')
      .height('100%')

      // === 弹窗 ===
      if (this.showDialog) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#000000')
          .opacity(0.4)
          .onClick(() => {
            this.showDialog = false;
          })

        Column() {
          Text(this.dialogMode === 'add' ? '添加课程' : '编辑课程')
            .fontSize(18)
            .fontColor('#333333')
            .fontWeight(FontWeight.Bold)
            .margin({ bottom: 16 })

          Row() {
            Text('课程名').fontSize(14).fontColor('#666666').width(60)
            TextInput({ text: this.formName, placeholder: '如：高等数学' })
              .fontSize(14)
              .layoutWeight(1)
              .onChange((value: string) => { this.formName = value; })
          }
          .width('100%')
          .margin({ bottom: 12 })

          Row() {
            Text('地点').fontSize(14).fontColor('#666666').width(60)
            TextInput({ text: this.formLocation, placeholder: '如：教三楼301' })
              .fontSize(14)
              .layoutWeight(1)
              .onChange((value: string) => { this.formLocation = value; })
          }
          .width('100%')
          .margin({ bottom: 12 })

          Row() {
            Text('教师').fontSize(14).fontColor('#666666').width(60)
            TextInput({ text: this.formTeacher, placeholder: '如：张老师' })
              .fontSize(14)
              .layoutWeight(1)
              .onChange((value: string) => { this.formTeacher = value; })
          }
          .width('100%')
          .margin({ bottom: 12 })

          Row() {
            Text('星期').fontSize(14).fontColor('#666666').width(60)
            ForEach(this.getDayArray(), (day: number) => {
              Button(scheduleViewModel.getDayName(day))
                .fontSize(11)
                .height(30)
                .backgroundColor(this.formDayOfWeek === day ? '#66BB6A' : '#F5F5F5')
                .fontColor(this.formDayOfWeek === day ? Color.White : '#999999')
                .borderRadius(4)
                .margin({ right: 4 })
                .onClick(() => { this.formDayOfWeek = day; })
            }, (day: number) => day.toString())
          }
          .width('100%')
          .margin({ bottom: 12 })

          Row() {
            Text('节次').fontSize(14).fontColor('#666666').width(60)
            Text(`${this.formStartPeriod}-${this.formEndPeriod} 节`)
              .fontSize(14)
              .fontColor('#333333')
          }
          .width('100%')
          .margin({ bottom: 16 })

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
                    message: `确定要删除"${this.formName}"吗？`,
                    primaryButton: {
                      value: '确定',
                      action: () => { this.deleteCourse(); }
                    },
                    secondaryButton: {
                      value: '取消',
                      action: () => {}
                    }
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
              .onClick(() => { this.saveCourse(); })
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
