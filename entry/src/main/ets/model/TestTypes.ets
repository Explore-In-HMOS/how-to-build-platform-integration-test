export enum TestStatus {
  NOT_RUN = 'NOT_RUN',
  RUNNING = 'RUNNING',
  PASSED = 'PASSED',
  FAILED = 'FAILED'
}

export interface ModuleResult {
  status: TestStatus;
  detail: string;
  durationMs: number;
  updatedAt: number;
}

export enum ModuleKey {
  IME = 'ime',
  AUTH = 'auth',
  PUSH = 'push',
  GESTURE = 'gesture',
  CERT = 'cert',
  RESOURCE = 'resource',
  ACTIVITY = 'activity'
}

export interface ModuleDescriptor {
  key: ModuleKey;
  title: string;
  subtitle: string;
  route: string;
}

export const TEST_MODULES: ModuleDescriptor[] = [
  { key: ModuleKey.IME, title: 'Input Method', subtitle: 'IMEKit', route: 'pages/IMETestPanel' },
  { key: ModuleKey.AUTH, title: 'Huawei ID Login', subtitle: 'AccountKit', route: 'pages/AccountLoginTest' },
  { key: ModuleKey.PUSH, title: 'Push Extension', subtitle: 'PushKit', route: 'pages/PushExtensionTest' },
  {
    key: ModuleKey.GESTURE, title: 'Accessibility Gesture',
    subtitle: 'AccessibilityKit', route: 'pages/GestureCaptureTest'
  },
  { key: ModuleKey.CERT, title: 'Certificate Verify', subtitle: 'DeviceCertificateKit', route: 'pages/CryptoCertTest' },
  { key: ModuleKey.RESOURCE, title: 'Raw Resource', subtitle: 'LocalizationKit', route: 'pages/RawResourceTest' },
  {
    key: ModuleKey.ACTIVITY, title: 'User Activity',
    subtitle: 'MultimodalAwarenessKit', route: 'pages/UserActivityTest'
  }
];

export function freshResult(): ModuleResult {
  return { status: TestStatus.NOT_RUN, detail: 'Not run yet', durationMs: 0, updatedAt: 0 };
}

export function statusLabel(status: TestStatus): string {
  switch (status) {
    case TestStatus.PASSED: return 'PASS';
    case TestStatus.FAILED: return 'FAIL';
    case TestStatus.RUNNING: return '...';
    default: return '-';
  }
}

export function statusColor(status: TestStatus): string {
  switch (status) {
    case TestStatus.PASSED: return '#2ECC71';
    case TestStatus.FAILED: return '#E74C3C';
    case TestStatus.RUNNING: return '#F1C40F';
    default: return '#808080';
  }
}
