import { PushExtensionAbility, pushCommon } from '@kit.PushKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0003;
const TAG = 'WatchPushHandler';

/**
 * Background push processing extension. Runs independent of the main UI ability's
 * lifecycle. Its `PushExtensionContext` is a minimal ExtensionContext (no
 * resourceManager/Preferences access), so results are recorded by the interactive
 * Push test page instead of from here; this class demonstrates the real
 * PushExtensionAbility/PushExtensionContext/onReceiveMessage surface.
 */
export default class WatchPushHandler extends PushExtensionAbility {
  onReceiveMessage(payload: pushCommon.PushPayload): void {
    hilog.info(DOMAIN, TAG, 'onReceiveMessage, type=%{public}s data=%{public}s', payload.type, payload.data);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, 'onDestroy');
  }
}
