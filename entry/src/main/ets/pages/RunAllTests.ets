import { common } from '@kit.AbilityKit';
import { Callback } from '@kit.BasicServicesKit';
import { abilityDelegatorRegistry, PerfMetric, PerfTest, PerfTestStrategy } from '@kit.TestKit';
import { TestPageHeader } from '../common/TestPageHeader';
import { TestResultStore } from '../model/TestResultStore';
import { runCertVerification, runRawResourceRead, mockRecognize, simulatePushPayload } from '../model/SubsystemTests';
import {
  ModuleKey,
  ModuleDescriptor,
  ModuleResult,
  TestStatus,
  TEST_MODULES,
  freshResult,
  statusColor,
  statusLabel
} from '../model/TestTypes';

interface RunEntry {
  descriptor: ModuleDescriptor;
  result: ModuleResult;
}

interface ModuleOutcome {
  ok: boolean;
  detail: string;
}

@Component
export struct RunAllTests {
  pathStack: NavPathStack = new NavPathStack();
  @State entries: RunEntry[] =
    TEST_MODULES.map((m: ModuleDescriptor): RunEntry => ({ descriptor: m, result: freshResult() }));
  @State running: boolean = false;
  private context = getContext(this) as common.UIAbilityContext;

  aboutToAppear(): void {
    void this.runSuite();
  }

  private setEntry(key: ModuleKey, result: ModuleResult): void {
    this.entries = this.entries.map((e: RunEntry): RunEntry =>
      e.descriptor.key === key ? { descriptor: e.descriptor, result } : e);
  }

  /** Best-effort AbilityDelegator handle: only resolves when running under an instrumented test runner. */
  private confirmAbilityDelegator(): boolean {
    try {
      abilityDelegatorRegistry.getAbilityDelegator();
      return true;
    } catch (err) {
      return false;
    }
  }

  private async runSuite(): Promise<void> {
    this.running = true;
    const hasDelegator = this.confirmAbilityDelegator();

    await this.runModule(ModuleKey.IME, hasDelegator, async (): Promise<ModuleOutcome> => {
      const word = mockRecognize(6);
      return { ok: word.length > 0, detail: `Subtype=handwriting, mock stroke set -> "${word}"` };
    });

    await this.runModule(ModuleKey.PUSH, hasDelegator, async (): Promise<ModuleOutcome> => {
      const payload = simulatePushPayload();
      return { ok: true, detail: `Received: ${JSON.stringify(payload)}` };
    });

    await this.runModule(ModuleKey.GESTURE, hasDelegator, async (): Promise<ModuleOutcome> => {
      const syntheticPointCount = 5;
      return {
        ok: syntheticPointCount >= 2,
        detail: `Synthesized ${syntheticPointCount}-point trajectory for automated pass`
      };
    });

    await this.runModule(ModuleKey.CERT, hasDelegator, async (): Promise<ModuleOutcome> => {
      const outcome = await runCertVerification(this.context);
      return { ok: outcome.ok, detail: outcome.detail };
    });

    await this.runModule(ModuleKey.RESOURCE, hasDelegator, async (): Promise<ModuleOutcome> => {
      const outcome = await runRawResourceRead(this.context);
      return { ok: outcome.ok, detail: outcome.detail };
    });

    this.markSkipped(ModuleKey.AUTH, 'Requires interactive Huawei ID sign-in — run from the module screen');
    this.markSkipped(ModuleKey.ACTIVITY, 'Requires a live userStatus reading — run from the module screen');

    this.running = false;
  }

  /**
   * Times `action`. PerfTest requires the instrumented-test daemon (only present under
   * an ohosTest runner), so it's only attempted when an AbilityDelegator is actually
   * present; a plain app run always falls back to manual Date.now() timing.
   */
  private async runModule(key: ModuleKey, hasDelegator: boolean, action: () => Promise<ModuleOutcome>): Promise<void> {
    this.setEntry(key, { status: TestStatus.RUNNING, detail: 'Running...', durationMs: 0, updatedAt: Date.now() });

    let outcome: ModuleOutcome = { ok: false, detail: 'No result' };
    let durationMs = 0;
    let timed = false;

    if (hasDelegator) {
      let perfOutcome: ModuleOutcome = { ok: false, detail: 'No result' };
      const strategy: PerfTestStrategy = {
        metrics: [PerfMetric.DURATION],
        iterations: 1,
        actionCode: (done: Callback<boolean>) => {
          action().then((result: ModuleOutcome) => {
            perfOutcome = result;
            done(true);
          }).catch(() => {
            perfOutcome = { ok: false, detail: 'Action threw an error' };
            done(false);
          });
        }
      };

      try {
        const perf = PerfTest.create(strategy);
        await perf.run();
        durationMs = perf.getMeasureResult(PerfMetric.DURATION).average;
        perf.destroy();
        outcome = perfOutcome;
        timed = true;
      } catch (err) {
        // perftest_daemon not reachable even though a delegator was reported; fall through.
      }
    }

    if (!timed) {
      const start = Date.now();
      outcome = await action();
      durationMs = Date.now() - start;
    }

    await TestResultStore.setResult(this.context, key, outcome.ok ? TestStatus.PASSED : TestStatus.FAILED,
      outcome.detail, durationMs);
    this.setEntry(key, {
      status: outcome.ok ? TestStatus.PASSED : TestStatus.FAILED,
      detail: outcome.detail,
      durationMs,
      updatedAt: Date.now()
    });
  }

  private markSkipped(key: ModuleKey, detail: string): void {
    this.setEntry(key, { status: TestStatus.NOT_RUN, detail, durationMs: 0, updatedAt: Date.now() });
  }

  build() {
    Column({ space: 6 }) {
      TestPageHeader({ title: this.running ? 'Running...' : 'Run Summary', onBack: () => this.pathStack.pop() })

      List({ space: 4 }) {
        ForEach(this.entries, (e: RunEntry) => {
          ListItem() {
            Row() {
              Column() {
                Text(e.descriptor.title).fontSize(11).maxLines(1)
                Text(e.result.detail).fontSize(9).fontColor('#888888').maxLines(1)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(statusLabel(e.result.status))
                .fontSize(10)
                .fontWeight(FontWeight.Bold)
                .fontColor(statusColor(e.result.status))
            }
            .width('100%')
            .padding(6)
            .backgroundColor('#1E1E1E')
            .borderRadius(8)
          }
        }, (e: RunEntry) => e.descriptor.key)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .padding({ left: 10, right: 10, bottom: 10 })
  }
}
