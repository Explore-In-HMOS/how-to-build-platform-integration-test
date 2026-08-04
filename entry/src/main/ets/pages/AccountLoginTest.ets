import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { LoginPanel, LoginWithHuaweiIDButton, loginComponentManager } from '@kit.AccountKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { ResultBanner } from '../common/ResultBanner';
import { TestResultStore } from '../model/TestResultStore';
import { ModuleKey, ModuleResult, TestStatus, freshResult } from '../model/TestTypes';

function maskAccountId(id: string): string {
  if (id.length <= 4) {
    return '****';
  }
  return `${id.substring(0, 2)}***${id.substring(id.length - 2)}`;
}

@Component
export struct AccountLoginTest {
  pathStack: NavPathStack = new NavPathStack();
  @State result: ModuleResult = freshResult();
  @State maskedAccount: string = '';
  @State showPanel: boolean = true;
  @State accountKitAvailable: boolean = false;
  @State accountKitError: string = '';
  private context = getContext(this) as common.UIAbilityContext;
  private panelParams: loginComponentManager.LoginPanelParams | null = null;
  private buttonParams: loginComponentManager.LoginWithHuaweiIDButtonParams | null = null;
  private panelController: loginComponentManager.LoginPanelController | null = null;
  private buttonController: loginComponentManager.LoginWithHuaweiIDButtonController | null = null;

  aboutToAppear(): void {
    void this.refresh();
    this.initAccountKit();
  }

  // AccountKit's login components rely on an HMS runtime capability that isn't present on
  // every device/emulator; constructing them is deferred here (instead of as field
  // initializers) and guarded so a missing capability degrades the page instead of
  // crashing it during load.
  private initAccountKit(): void {
    try {
      const panelController = new loginComponentManager.LoginPanelController();
      const buttonController = new loginComponentManager.LoginWithHuaweiIDButtonController();
      panelController.onClickLoginWithHuaweiIDButton(
        (err: BusinessError, data: loginComponentManager.HuaweiIDCredential) => this.handleLoginResult(err, data));
      buttonController.onClickLoginWithHuaweiIDButton(
        (err: BusinessError, data: loginComponentManager.HuaweiIDCredential) => this.handleLoginResult(err, data));

      this.panelParams = {
        appInfo: {
          appIcon: $r('app.media.startIcon'),
          appName: 'Platform Integration Test'
        }
      };
      this.buttonParams = {
        style: loginComponentManager.Style.BUTTON_RED,
        borderRadius: 8
      };
      this.panelController = panelController;
      this.buttonController = buttonController;
      this.accountKitAvailable = true;
    } catch (err) {
      const message = (err as BusinessError).message ?? 'AccountKit is unavailable on this device';
      this.accountKitError = message;
      void TestResultStore.setResult(
        this.context, ModuleKey.AUTH, TestStatus.FAILED, `AccountKit init failed: ${message}`)
        .then(() => this.refresh());
    }
  }

  private handleLoginResult(err: BusinessError, data: loginComponentManager.HuaweiIDCredential): void {
    if (err) {
      void TestResultStore.setResult(this.context, ModuleKey.AUTH, TestStatus.FAILED, `Login failed: ${err.message}`)
        .then(() => this.refresh());
      return;
    }
    const maskedId = maskAccountId(data.authorizationCode);
    this.maskedAccount = maskedId;
    void TestResultStore.setResult(this.context, ModuleKey.AUTH, TestStatus.PASSED, `Signed in as ${maskedId}`)
      .then(() => this.refresh());
  }

  private async refresh(): Promise<void> {
    const stored = await TestResultStore.getResult(this.context, ModuleKey.AUTH);
    if (stored) {
      this.result = stored;
    }
  }

  build() {
    Column({ space: 10 }) {
      TestPageHeader({ title: 'Huawei ID Login', onBack: () => this.pathStack.pop() })
      ResultBanner({ result: this.result })

      if (this.accountKitAvailable && this.panelParams !== null && this.panelController !== null) {
        Text('LoginPanel').fontSize(11).fontColor('#AAAAAA').alignSelf(ItemAlign.Start)
        LoginPanel({ show: $showPanel, params: this.panelParams, controller: this.panelController })
          .width('100%')
          .height(90)
      }

      if (this.accountKitAvailable && this.buttonParams !== null && this.buttonController !== null) {
        Text('LoginWithHuaweiIDButton').fontSize(11).fontColor('#AAAAAA').alignSelf(ItemAlign.Start)
        LoginWithHuaweiIDButton({ params: this.buttonParams, controller: this.buttonController })
          .width('90%')
          .height(36)
      }

      if (!this.accountKitAvailable) {
        Text(`AccountKit sign-in is unavailable on this device: ${this.accountKitError}`)
          .fontSize(11)
          .fontColor('#E74C3C')
          .textAlign(TextAlign.Center)
      }

      if (this.maskedAccount.length > 0) {
        Text(`Account: ${this.maskedAccount}`).fontSize(11).fontColor('#AAAAAA')
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
