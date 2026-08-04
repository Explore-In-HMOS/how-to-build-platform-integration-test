import { common } from '@kit.AbilityKit';
import { GesturePath, GesturePoint } from '@kit.AccessibilityKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

const MIN_POINTS_TO_PASS = 2;

@Component
export struct GestureCaptureTest {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  @State capturedPoints: GesturePoint[] = [];
  @State recording: boolean = false;
  private startTime: number = 0;
  private context = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    void this.refresh();
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.GESTURE);
    if (stored) {
      this.result = stored;
    }
  }

  private startRecording(): void {
    this.capturedPoints = [];
    this.startTime = Date.now();
    this.recording = true;
  }

  private handleTouchMove(event: TouchEvent): void {
    if (!this.recording) {
      return;
    }
    const touch = event.touches[0];
    if (!touch) {
      return;
    }
    this.capturedPoints = [...this.capturedPoints, new GesturePoint(touch.x, touch.y)];
  }

  private finishRecording(): void {
    if (!this.recording) {
      return;
    }
    this.recording = false;

    const durationTime = Date.now() - this.startTime;
    const path = new GesturePath(durationTime);
    path.points = this.capturedPoints;

    const passed = path.points.length >= MIN_POINTS_TO_PASS;
    void TestResultStore.setResult(
      this.context,
      ModuleKey.GESTURE,
      passed ? TestStatus.PASSED : TestStatus.FAILED,
      passed
        ? `Captured ${path.points.length} points over ${path.durationTime}ms`
        : 'Too few points captured — draw a longer stroke',
      path.durationTime,
    ).then(() => this.refresh());
  }

  build() {
    Column({ space: 8 }) {
      TestPageHeader({ title: 'Accessibility Gesture', onBack: () => this.pathStack.pop() })
      ResultBanner({ result: this.result })

      Stack() {
        ForEach(this.capturedPoints, (p: GesturePoint) => {
          Circle({ width: 4, height: 4 })
            .fill('#3D5AFE')
            .position({ x: p.positionX, y: p.positionY })
        }, (p: GesturePoint) => `${p.positionX}_${p.positionY}`)

        if (this.capturedPoints.length === 0 && !this.recording) {
          Text('Tap "Record" then draw a trajectory here')
            .fontSize(11)
            .fontColor('#AAAAAA')
        }
      }
      .width('100%')
      .height(120)
      .backgroundColor('#101010')
      .borderRadius(10)
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Move) {
          this.handleTouchMove(event);
        }
      })

      Row({ space: 8 }) {
        Button(this.recording ? 'Recording...' : 'Record')
          .fontSize(12)
          .layoutWeight(1)
          .onClick(() => this.startRecording())
        Button('Finish')
          .fontSize(12)
          .layoutWeight(1)
          .onClick(() => this.finishRecording())
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
