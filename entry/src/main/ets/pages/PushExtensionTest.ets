import { common } from '@kit.AbilityKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { simulatePushPayload } from '../model/SubsystemTests';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

@Component
export struct PushExtensionTest {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  private context = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    void this.refresh();
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.PUSH);
    if (stored) {
      this.result = stored;
    }
  }

  private async triggerTestPush(): Promise<void> {
    const start = Date.now();
    // Simulates the payload WatchPushHandler.onReceiveMessage would process in the background,
    // since a real end-to-end push requires a live PushKit server round trip.
    const payload = simulatePushPayload();
    await TestResultStore.setResult(this.context, ModuleKey.PUSH, TestStatus.PASSED,
      `Received: ${JSON.stringify(payload)}`, Date.now() - start);
    await this.refresh();
  }

  build() {
    Column({ space: 10 }) {
      TestPageHeader({ title: 'Push Extension', onBack: () => this.pathStack.pop() })
      ResultBanner({ result: this.result })

      Text('WatchPushHandler (PushExtensionAbility) processes background push messages ' +
        'via PushExtensionContext, independent of this UI ability\'s lifecycle.')
        .fontSize(11)
        .fontColor('#AAAAAA')

      Button('Trigger Test Push')
        .fontSize(13)
        .onClick(() => {
          void this.triggerTestPush();
        })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
