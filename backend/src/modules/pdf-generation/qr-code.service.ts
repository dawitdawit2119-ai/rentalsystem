import { Injectable, Logger } from '@nestjs/common';
import * as QRCode from 'qrcode';

@Injectable()
export class QrCodeService {
  private readonly logger = new Logger(QrCodeService.name);

  /**
   * Generates a PNG Buffer of the QR code
   */
  async generateQrCodeBuffer(data: string): Promise<Buffer> {
    try {
      const buffer = await QRCode.toBuffer(data, {
        type: 'png',
        width: 250,
        margin: 2,
        color: {
          dark: '#0f2942', // Dark Ethiopian navy
          light: '#ffffff',
        },
        errorCorrectionLevel: 'H',
      });
      return buffer;
    } catch (err) {
      this.logger.error(`Failed to generate QR code buffer: ${err.message}`);
      throw err;
    }
  }

  /**
   * Generates a Data URL (base64 PNG) of the QR code
   */
  async generateQrCodeDataUrl(data: string): Promise<string> {
    try {
      return await QRCode.toDataURL(data, {
        width: 250,
        margin: 2,
        color: {
          dark: '#0f2942',
          light: '#ffffff',
        },
        errorCorrectionLevel: 'H',
      });
    } catch (err) {
      this.logger.error(`Failed to generate QR code data URL: ${err.message}`);
      throw err;
    }
  }
}
