import { common } from '@kit.AbilityKit';
import { userStatus } from '@kit.MultimodalAwarenessKit';
import { BusinessError, Callback } from '@kit.BasicServicesKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

function describeClassification(classification: userStatus.UserClassification): string {
  const group = classification.ageGroup === userStatus.UserAgeGroup.CHILD ? 'Child' : 'Others';
  const confidence: number = classification.confidence === undefined ? 0 : classification.confidence;
  return `${group} (confidence ${confidence.toFixed(2)})`;
}

@Component
export struct UserActivityTest {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  @State currentState: string = 'Not subscribed';
  @State subscribed: boolean = false;
  private context = getContext(this) as common.UIAbilityContext;
  private listener: Callback<userStatus.UserClassification> = (classification: userStatus.UserClassification): void => {
    this.currentState = describeClassification(classification);
    void TestResultStore.setResult(this.context, ModuleKey.ACTIVITY, TestStatus.PASSED,
      `Classification: ${this.currentState}`).then(() => this.refresh());
  };

  aboutToAppear(): void {
    void this.refresh();
  }

  aboutToDisappear(): void {
    if (this.subscribed) {
      userStatus.off('userAgeGroupDetected', this.listener);
      this.subscribed = false;
    }
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.ACTIVITY);
    if (stored) {
      this.result = stored;
    }
  }

  private subscribe(): void {
    if (this.subscribed) {
      return;
    }
    try {
      userStatus.on('userAgeGroupDetected', this.listener);
      this.subscribed = true;
      this.currentState = 'Waiting for first reading...';
    } catch (err) {
      const message = (err as BusinessError).message ?? 'unknown error';
      void TestResultStore.setResult(this.context, ModuleKey.ACTIVITY, TestStatus.FAILED,
        `Subscribe failed: ${message}`).then(() => this.refresh());
    }
  }

  build() {
    Column({ space: 10 }) {
      TestPageHeader({ title: 'User Classification', onBack: () => this.pathStack.pop() })
      ResultBanner({ result: this.result })

      Text('userStatus (MultimodalAwarenessKit) reports age-group classification, not motion state, on this SDK.')
        .fontSize(10)
        .fontColor('#888888')
        .textAlign(TextAlign.Center)

      Text(this.currentState)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)

      Button(this.subscribed ? 'Subscribed' : 'Subscribe to userStatus')
        .fontSize(12)
        .enabled(!this.subscribed)
        .onClick(() => this.subscribe())
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
