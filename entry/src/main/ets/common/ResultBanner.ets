import { ModuleResult, TestStatus, statusColor, statusLabel } from '../model/TestTypes';

@Component
export struct ResultBanner {
  result: ModuleResult = { status: TestStatus.NOT_RUN, detail: 'Not run yet', durationMs: 0, updatedAt: 0 };

  build() {
    Column() {
      Text(statusLabel(this.result.status))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(statusColor(this.result.status))

      Text(this.result.detail)
        .fontSize(11)
        .fontColor('#AAAAAA')
        .textAlign(TextAlign.Center)
        .margin({ top: 2 })
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#1E1E1E')
    .borderRadius(10)
  }
}
