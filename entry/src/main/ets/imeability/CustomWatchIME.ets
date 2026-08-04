import {
  InputMethodExtensionAbility,
  InputMethodExtensionContext,
  InputMethodSubtype,
  inputMethodEngine
} from '@kit.IMEKit';
import { Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { TestResultStore } from '../model/TestResultStore';
import { ModuleKey, TestStatus } from '../model/TestTypes';

const DOMAIN = 0x0002;
const TAG = 'CustomWatchIME';

/**
 * Handwriting-capable watch IME. Subtypes (voice/handwriting/T9) are declared in
 * resources/base/profile/input_method_config.json; this ability only reacts to
 * which one the system currently has active.
 */
export default class CustomWatchIME extends InputMethodExtensionAbility {
  private activeSubtypeId: string = 'default';

  onCreate(want: Want): void {
    const context: InputMethodExtensionContext = this.context;
    hilog.info(DOMAIN, TAG, 'onCreate, bundle=%{public}s', context.extensionAbilityInfo.bundleName);

    const inputMethodAbility = inputMethodEngine.getInputMethodAbility();

    inputMethodAbility.on('inputStart', () => {
      hilog.info(DOMAIN, TAG, 'inputStart, subtype=%{public}s', this.activeSubtypeId);
      void TestResultStore.setResult(context, ModuleKey.IME, TestStatus.PASSED,
        `Bound to client, subtype=${this.activeSubtypeId}`);
    });

    inputMethodAbility.on('setSubtype', (subtype: InputMethodSubtype) => {
      this.activeSubtypeId = subtype.id;
      hilog.info(DOMAIN, TAG, 'setSubtype, id=%{public}s', subtype.id);
      void TestResultStore.setResult(context, ModuleKey.IME, TestStatus.PASSED,
        `Active subtype changed to ${subtype.id}`);
    });

    inputMethodAbility.on('inputStop', () => {
      hilog.info(DOMAIN, TAG, 'inputStop');
    });

    void TestResultStore.setResult(context, ModuleKey.IME, TestStatus.PASSED, 'Extension registered');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onDestroy');
  }
}
