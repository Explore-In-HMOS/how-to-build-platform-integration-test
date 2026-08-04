import { common } from '@kit.AbilityKit';
import { cert } from '@kit.DeviceCertificateKit';
import { fileIo } from '@kit.CoreFileKit';
import type { resourceManager } from '@kit.LocalizationKit';
import { BusinessError } from '@kit.BasicServicesKit';

const SAMPLE_CERT_RAWFILE = 'sample_cert.der';
const SAMPLE_DATA_RAWFILE = 'sample_data.bin';
const MOCK_WORDS: string[] = ['hello', 'watch', 'test', 'huawei', 'ime'];

function bytesToString(data: Uint8Array): string {
  let text = '';
  for (let i = 0; i < data.length; i++) {
    text += String.fromCharCode(data[i]);
  }
  return text;
}

export interface CertVerifyOutcome {
  ok: boolean;
  detail: string;
  subject: string;
  issuer: string;
  validity: string;
}

/** Parses and verifies the bundled self-signed sample cert via DeviceCertificateKit's `cert` module. */
export async function runCertVerification(context: common.Context): Promise<CertVerifyOutcome> {
  try {
    const certBytes = context.resourceManager.getRawFileContentSync(SAMPLE_CERT_RAWFILE);
    const encodingBlob: cert.EncodingBlob = {
      data: certBytes,
      encodingFormat: cert.EncodingFormat.FORMAT_DER
    };
    const x509Cert = await cert.createX509Cert(encodingBlob);
    const subject = bytesToString(x509Cert.getSubjectName().data);
    const issuer = x509Cert.getIssuerName(cert.EncodingType.ENCODING_UTF8);
    const validity = `${x509Cert.getNotBeforeTime()} - ${x509Cert.getNotAfterTime()}`;

    await x509Cert.verify(x509Cert.getPublicKey());

    return { ok: true, detail: `Verified ${subject}`, subject, issuer, validity };
  } catch (err) {
    const message = (err as BusinessError).message ?? 'unknown error';
    return { ok: false, detail: `Verify failed: ${message}`, subject: '', issuer: '', validity: '' };
  }
}

export interface RawResourceOutcome {
  ok: boolean;
  detail: string;
  offset: number;
  length: number;
  checksum: number;
  preview: string;
}

/** Opens the bundled sample resource via RawFileDescriptor and confirms byte-level read access. */
export async function runRawResourceRead(context: common.Context): Promise<RawResourceOutcome> {
  try {
    const rawFd: resourceManager.RawFileDescriptor = context.resourceManager.getRawFdSync(SAMPLE_DATA_RAWFILE);
    const buffer = new ArrayBuffer(rawFd.length);
    fileIo.readSync(rawFd.fd, buffer, { offset: rawFd.offset, length: rawFd.length });
    context.resourceManager.closeRawFdSync(SAMPLE_DATA_RAWFILE);

    const bytes = new Uint8Array(buffer);
    let sum = 0;
    for (let i = 0; i < bytes.length; i++) {
      sum = (sum + bytes[i]) % 65536;
    }
    const preview = bytesToString(bytes.slice(0, Math.min(16, bytes.length)));

    return {
      ok: true,
      detail: `offset=${rawFd.offset}, length=${rawFd.length}, checksum=${sum}`,
      offset: rawFd.offset,
      length: rawFd.length,
      checksum: sum,
      preview
    };
  } catch (err) {
    const message = (err as BusinessError).message ?? 'unknown error';
    return { ok: false, detail: `Read failed: ${message}`, offset: 0, length: 0, checksum: 0, preview: '' };
  }
}

/** Deterministic stand-in for real handwriting recognition, keyed off stroke count. */
export function mockRecognize(strokeCount: number): string {
  if (strokeCount <= 0) {
    return '';
  }
  return MOCK_WORDS[strokeCount % MOCK_WORDS.length];
}

export interface PushSimPayload {
  title: string;
  body: string;
}

/** Builds a local test push payload, standing in for a real PushKit-delivered message. */
export function simulatePushPayload(): PushSimPayload {
  return { title: 'Test Notification', body: `Ping at ${new Date().toLocaleTimeString()}` };
}
