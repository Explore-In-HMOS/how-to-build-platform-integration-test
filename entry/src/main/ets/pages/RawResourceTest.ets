import { common } from '@kit.AbilityKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { runRawResourceRead } from '../model/SubsystemTests';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

@Component
export struct RawResourceTest {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  @State rawOffset: number = 0;
  @State rawLength: number = 0;
  @State checksum: number = 0;
  @State preview: string = '';
  private context = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    void this.refresh();
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.RESOURCE);
    if (stored) {
      this.result = stored;
    }
  }

  private async readRawResource(): Promise<void> {
    const start = Date.now();
    const outcome = await runRawResourceRead(this.context);
    this.rawOffset = outcome.offset;
    this.rawLength = outcome.length;
    this.checksum = outcome.checksum;
    this.preview = outcome.preview;

    await TestResultStore.setResult(
      this.context,
      ModuleKey.RESOURCE,
      outcome.ok ? TestStatus.PASSED : TestStatus.FAILED,
      outcome.detail,
      Date.now() - start,
    );
    await this.refresh();
  }

  build() {
    Column({ space: 8 }) {
      TestPageHeader({ title: 'Raw Resource', onBack: () => this.pathStack.pop() })
      ResultBanner({ result: this.result })

      if (this.rawLength > 0) {
        Text(`offset=${this.rawOffset} length=${this.rawLength}`).fontSize(10).fontColor('#AAAAAA')
        Text(`checksum=${this.checksum}`).fontSize(10).fontColor('#AAAAAA')
        Text(`preview="${this.preview}"`).fontSize(10).fontColor('#AAAAAA').maxLines(2)
      }

      Button('Read via RawFileDescriptor')
        .fontSize(12)
        .onClick(() => {
          void this.readRawResource();
        })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
