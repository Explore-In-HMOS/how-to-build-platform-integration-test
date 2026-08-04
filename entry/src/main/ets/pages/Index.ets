import { ArcList, ArcListItem, ArcListAttribute, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { TestResultStore } from '../model/TestResultStore';
import {
  ModuleDescriptor, ModuleResult, TEST_MODULES, freshResult, statusColor, statusLabel
} from '../model/TestTypes';
import { IMETestPanel } from './IMETestPanel';
import { AccountLoginTest } from './AccountLoginTest';
import { PushExtensionTest } from './PushExtensionTest';
import { GestureCaptureTest } from './GestureCaptureTest';
import { CryptoCertTest } from './CryptoCertTest';
import { RawResourceTest } from './RawResourceTest';
import { UserActivityTest } from './UserActivityTest';
import { RunAllTests } from './RunAllTests';

interface DashboardEntry {
  descriptor: ModuleDescriptor;
  result: ModuleResult;
}

@Entry
@Component
struct Index {
  @State entries: DashboardEntry[] =
    TEST_MODULES.map((m: ModuleDescriptor): DashboardEntry => ({ descriptor: m, result: freshResult() }));
  private context = getContext(this) as common.UIAbilityContext;
  private pathStack: NavPathStack = new NavPathStack();

  aboutToAppear(): void {
    void this.refreshResults();
  }

  private async refreshResults(): Promise<void> {
    const keys = TEST_MODULES.map((m: ModuleDescriptor) => m.key);
    const map = await TestResultStore.getAllResults(this.context, keys);
    this.entries = TEST_MODULES.map((m: ModuleDescriptor): DashboardEntry =>
      ({ descriptor: m, result: map.get(m.key) ?? freshResult() }));
  }

  @Builder
  PageMap(name: string) {
    NavDestination() {
      if (name === 'pages/IMETestPanel') {
        IMETestPanel({ pathStack: this.pathStack })
      } else if (name === 'pages/AccountLoginTest') {
        AccountLoginTest({ pathStack: this.pathStack })
      } else if (name === 'pages/PushExtensionTest') {
        PushExtensionTest({ pathStack: this.pathStack })
      } else if (name === 'pages/GestureCaptureTest') {
        GestureCaptureTest({ pathStack: this.pathStack })
      } else if (name === 'pages/CryptoCertTest') {
        CryptoCertTest({ pathStack: this.pathStack })
      } else if (name === 'pages/RawResourceTest') {
        RawResourceTest({ pathStack: this.pathStack })
      } else if (name === 'pages/UserActivityTest') {
        UserActivityTest({ pathStack: this.pathStack })
      } else if (name === 'pages/RunAllTests') {
        RunAllTests({ pathStack: this.pathStack })
      }
    }
    .hideTitleBar(true)
  }

  @Builder
  ModuleCard(m: ModuleDescriptor, result: ModuleResult) {
    Row() {
      Column() {
        Text(m.title).fontSize(13).fontWeight(FontWeight.Medium).maxLines(1)
        Text(m.subtitle).fontSize(10).fontColor('#808080').maxLines(1)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(statusLabel(result.status))
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(statusColor(result.status))
    }
    .width('100%')
    .padding(8)
    .backgroundColor('#1E1E1E')
    .borderRadius(10)
    .onClick(() => {
      this.pathStack.pushPath({ name: m.route });
    })
  }

  build() {
    Navigation(this.pathStack) {
      Column() {
        Text('Integration Tests')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 6, bottom: 4 })

        ArcList() {
          ForEach(this.entries, (e: DashboardEntry) => {
            ArcListItem() {
              this.ModuleCard(e.descriptor, e.result)
            }
          }, (e: DashboardEntry) => e.descriptor.key)

          ArcListItem() {
            Button('Run All Tests')
              .width('90%')
              .fontSize(13)
              .onClick(() => {
                this.pathStack.pushPath({ name: 'pages/RunAllTests' });
              })
          }
          .margin({ top: 4, bottom: 12 })
        }
        .space(LengthMetrics.vp(6))
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .padding({ left: 10, right: 10 })
    }
    .navDestination(this.PageMap)
    .mode(NavigationMode.Stack)
    .hideTitleBar(true)
    .onNavBarStateChange((isVisible: boolean) => {
      if (isVisible) {
        void this.refreshResults();
      }
    })
  }
}
