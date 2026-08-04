import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { ModuleKey, ModuleResult, TestStatus } from './TestTypes';

const DOMAIN = 0x0001;
const PREFERENCES_NAME = 'integration_test_results';

function statusKey(moduleKey: ModuleKey): string {
  return `${moduleKey}.status`;
}

function detailKey(moduleKey: ModuleKey): string {
  return `${moduleKey}.detail`;
}

function durationKey(moduleKey: ModuleKey): string {
  return `${moduleKey}.durationMs`;
}

function updatedAtKey(moduleKey: ModuleKey): string {
  return `${moduleKey}.updatedAt`;
}

function toTestStatus(value: string): TestStatus {
  switch (value) {
    case TestStatus.PASSED: return TestStatus.PASSED;
    case TestStatus.FAILED: return TestStatus.FAILED;
    case TestStatus.RUNNING: return TestStatus.RUNNING;
    default: return TestStatus.NOT_RUN;
  }
}

/**
 * Preferences-backed so both the main UIAbility (dashboard/test panels) and the
 * IME extension ability can converge on one result set regardless of which
 * process each of them ends up running in. Fields are stored individually
 * (rather than as a serialized blob) since ArkTS disallows untyped JSON.parse results.
 */
export class TestResultStore {
  private static async getStore(context: common.Context): Promise<preferences.Preferences> {
    return preferences.getPreferences(context, PREFERENCES_NAME);
  }

  static async setResult(context: common.Context, moduleKey: ModuleKey, status: TestStatus, detail: string,
    durationMs: number = 0): Promise<void> {
    try {
      const store = await TestResultStore.getStore(context);
      await store.put(statusKey(moduleKey), status);
      await store.put(detailKey(moduleKey), detail);
      await store.put(durationKey(moduleKey), durationMs);
      await store.put(updatedAtKey(moduleKey), Date.now());
      await store.flush();
    } catch (err) {
      hilog.error(DOMAIN, 'TestResultStore', 'setResult failed for %{public}s: %{public}s',
        moduleKey, (err as BusinessError).message);
    }
  }

  static async getResult(context: common.Context, moduleKey: ModuleKey): Promise<ModuleResult | null> {
    try {
      const store = await TestResultStore.getStore(context);
      const statusValue = await store.get(statusKey(moduleKey), '');
      if (!statusValue) {
        return null;
      }
      const detailValue = await store.get(detailKey(moduleKey), '');
      const durationValue = await store.get(durationKey(moduleKey), 0);
      const updatedAtValue = await store.get(updatedAtKey(moduleKey), 0);
      return {
        status: toTestStatus(statusValue as string),
        detail: detailValue as string,
        durationMs: durationValue as number,
        updatedAt: updatedAtValue as number
      };
    } catch (err) {
      hilog.error(DOMAIN, 'TestResultStore', 'getResult failed for %{public}s: %{public}s',
        moduleKey, (err as BusinessError).message);
      return null;
    }
  }

  static async getAllResults(
    context: common.Context,
    moduleKeys: ModuleKey[]
  ): Promise<Map<ModuleKey, ModuleResult | null>> {
    const map = new Map<ModuleKey, ModuleResult | null>();
    for (const key of moduleKeys) {
      map.set(key, await TestResultStore.getResult(context, key));
    }
    return map;
  }
}
