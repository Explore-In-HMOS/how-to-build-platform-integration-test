import { common } from '@kit.AbilityKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { runCertVerification } from '../model/SubsystemTests';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

@Component
export struct CryptoCertTest {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  @State subject: string = '';
  @State issuer: string = '';
  @State validity: string = '';
  private context = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    void this.refresh();
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.CERT);
    if (stored) {
      this.result = stored;
    }
  }

  private async verifyCertificate(): Promise<void> {
    const start = Date.now();
    const outcome = await runCertVerification(this.context);
    this.subject = outcome.subject;
    this.issuer = outcome.issuer;
    this.validity = outcome.validity;

    await TestResultStore.setResult(
      this.context,
      ModuleKey.CERT,
      outcome.ok ? TestStatus.PASSED : TestStatus.FAILED,
      outcome.detail,
      Date.now() - start,
    );
    await this.refresh();
  }

  build() {
    Column({ space: 8 }) {
      TestPageHeader({ title: 'Certificate Verify', onBack: () => this.pathStack.pop() })
      ResultBanner({ result: this.result })

      if (this.subject.length > 0) {
        Text(`Subject: ${this.subject}`).fontSize(10).fontColor('#AAAAAA').maxLines(2)
        Text(`Issuer: ${this.issuer}`).fontSize(10).fontColor('#AAAAAA').maxLines(2)
        Text(`Validity: ${this.validity}`).fontSize(10).fontColor('#AAAAAA').maxLines(2)
      }

      Button('Verify Bundled X.509 Cert')
        .fontSize(12)
        .onClick(() => {
          void this.verifyCertificate();
        })
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
