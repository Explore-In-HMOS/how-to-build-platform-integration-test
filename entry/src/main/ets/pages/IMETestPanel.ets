import { common } from '@kit.AbilityKit';
import { InputMethodSubtype } from '@kit.IMEKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { mockRecognize } from '../model/SubsystemTests';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

const SUBTYPES: InputMethodSubtype[] = [
  { id: 'voice', name: 'com.example.platformintegrationtest.voice', label: 'Voice', locale: 'en-US', language: 'en' },
  {
    id: 'handwriting', name: 'com.example.platformintegrationtest.handwriting',
    label: 'Handwriting', locale: 'en-US', language: 'en'
  },
  { id: 't9', name: 'com.example.platformintegrationtest.t9', label: 'T9', locale: 'en-US', language: 'en' }
];

@Component
export struct IMETestPanel {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  @State activeSubtypeId: string = SUBTYPES[0].id;
  @State strokePoints: number = 0;
  @State recognizedText: string = '';
  private context = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    void this.refresh();
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.IME);
    if (stored) {
      this.result = stored;
    }
  }

  private selectSubtype(subtype: InputMethodSubtype): void {
    this.activeSubtypeId = subtype.id;
  }

  private recognizeStrokes(): void {
    const word = mockRecognize(this.strokePoints);
    if (word.length === 0) {
      this.recognizedText = '';
      return;
    }
    this.recognizedText = word;
    const durationMs = this.strokePoints * 4;
    void TestResultStore.setResult(
      this.context,
      ModuleKey.IME,
      TestStatus.PASSED,
      `Subtype=${this.activeSubtypeId}, ${this.strokePoints} pts -> "${word}"`,
      durationMs,
    ).then(() => this.refresh());
  }

  private resetStrokes(): void {
    this.strokePoints = 0;
    this.recognizedText = '';
  }

  build() {
    Column({ space: 8 }) {
      TestPageHeader({ title: 'Input Method', onBack: () => this.pathStack.pop() })

      ResultBanner({ result: this.result })

      Text('Subtype (InputMethodSubtype)').fontSize(11).fontColor('#AAAAAA').alignSelf(ItemAlign.Start)
      Row({ space: 6 }) {
        ForEach(SUBTYPES, (s: InputMethodSubtype) => {
          Text(s.label ?? s.id)
            .fontSize(11)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(8)
            .backgroundColor(this.activeSubtypeId === s.id ? '#3D5AFE' : '#2A2A2A')
            .onClick(() => this.selectSubtype(s))
        }, (s: InputMethodSubtype) => s.id)
      }

      Text('Handwriting pad (mock recognition)').fontSize(11).fontColor('#AAAAAA').alignSelf(ItemAlign.Start)
      Column() {
        Text(this.recognizedText.length > 0 ? this.recognizedText : `${this.strokePoints} pts captured`)
          .fontSize(13)
      }
      .width('100%')
      .height(70)
      .backgroundColor('#101010')
      .borderRadius(10)
      .justifyContent(FlexAlign.Center)
      .onTouch((event: TouchEvent) => {
        if (event.type === TouchType.Move) {
          this.strokePoints += 1;
        }
      })

      Row({ space: 8 }) {
        Button('Recognize').fontSize(12).layoutWeight(1).onClick(() => this.recognizeStrokes())
        Button('Clear').fontSize(12).layoutWeight(1).onClick(() => this.resetStrokes())
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
