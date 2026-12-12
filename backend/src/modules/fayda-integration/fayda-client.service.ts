import { Injectable, Logger, BadRequestException, InternalServerErrorException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import axios, { AxiosInstance } from 'axios';
import * as https from 'https';
import * as fs from 'fs';
import { FaydaCryptoService } from './fayda-crypto.service';

export interface FaydaSendOtpResult {
  transactionId: string;
  maskedPhone: string;
  expiresInSeconds: number;
}

export interface FaydaKycResult {
  finHash: string;
  fullNameEn: string;
  fullNameAm: string;
  phone: string;
  email?: string;
  dateOfBirth?: string;
  gender?: string;
  address?: string;
  region?: string;
  subcity?: string;
  woreda?: string;
  faydaTransactionId: string;
  signatureBase64: string;
}

@Injectable()
export class FaydaClientService {
  private readonly logger = new Logger(FaydaClientService.name);
  private readonly isSandbox: boolean;
  private readonly baseUrl: string;
  private readonly clientId: string;
  private readonly clientSecret: string;
  private httpClient: AxiosInstance;

  // In-memory mock storage for sandbox testing
  private mockOtpStore: Map<string, { otp: string; fin: string; phone: string; expiresAt: number }> =
    new Map();

  constructor(
    private readonly configService: ConfigService,
    private readonly cryptoService: FaydaCryptoService,
  ) {
    this.isSandbox = this.configService.get<string>('FAYDA_SANDBOX_MODE', 'true') === 'true';
    this.baseUrl = this.configService.get<string>('FAYDA_API_BASE_URL', 'https://sandbox.id.et/api/v1');
    this.clientId = this.configService.get<string>('FAYDA_CLIENT_ID', 'rentals_client');
    this.clientSecret = this.configService.get<string>('FAYDA_CLIENT_SECRET', '');

    this.initializeHttpClient();
  }

  private initializeHttpClient(): void {
    if (this.isSandbox) {
      this.logger.log('Fayda National ID Integration running in SANDBOX MOCK MODE');
      this.httpClient = axios.create({
        baseURL: this.baseUrl,
        timeout: 10000,
      });
      return;
    }

    // Production mTLS configuration
    try {
      const certPath = this.configService.get<string>('FAYDA_MTLS_CERT_PATH');
      const keyPath = this.configService.get<string>('FAYDA_MTLS_KEY_PATH');
      const caPath = this.configService.get<string>('FAYDA_MTLS_CA_PATH');

      if (!certPath || !keyPath) {
        this.logger.warn('mTLS cert or key paths not provided. Falling back to standard HTTPS');
        this.httpClient = axios.create({ baseURL: this.baseUrl, timeout: 15000 });
        return;
      }

      const httpsAgent = new https.Agent({
        cert: fs.readFileSync(certPath),
        key: fs.readFileSync(keyPath),
        ca: caPath ? fs.readFileSync(caPath) : undefined,
        rejectUnauthorized: true,
      });

      this.httpClient = axios.create({
        baseURL: this.baseUrl,
        timeout: 15000,
        httpsAgent,
        headers: {
          'X-Fayda-Client-Id': this.clientId,
          'Content-Type': 'application/json',
        },
      });

      this.logger.log('Fayda mTLS Production HTTP Client successfully configured with mutual certificates');
    } catch (err) {
      this.logger.error(`Failed to configure Fayda mTLS agent: ${err.message}. Operating in fallback mode.`);
      this.httpClient = axios.create({ baseURL: this.baseUrl, timeout: 15000 });
    }
  }

  /**
   * Request an OTP from Fayda for identity authentication or contract execution.
   */
  async sendOtp(rawFin: string, phone: string): Promise<FaydaSendOtpResult> {
    const finHash = this.cryptoService.hashFin(rawFin);

    if (this.isSandbox) {
      const transactionId = `fayda-tx-${Date.now()}-${Math.random().toString(36).substring(2, 8)}`;
      // Fixed test OTP '123456' for predictable sandbox testing
      const testOtp = '123456';
      const expiresInSeconds = 300; // 5 minutes

      this.mockOtpStore.set(transactionId, {
        otp: testOtp,
        fin: rawFin,
        phone,
        expiresAt: Date.now() + expiresInSeconds * 1000,
      });

      const maskedPhone = phone.replace(/(\+?251)(\d{2})\d+(\d{2})/, '$1$2******$3');
      this.logger.log(`[SANDBOX] Fayda OTP generated for FIN hash ${finHash.substring(0, 8)}... | Tx: ${transactionId} | Test OTP: ${testOtp}`);

      return {
        transactionId,
        maskedPhone,
        expiresInSeconds,
      };
    }

    // Production API Call
    try {
      const response = await this.httpClient.post('/identity/otp/send', {
        clientId: this.clientId,
        finHash,
        phone,
      });

      return {
        transactionId: response.data.transactionId,
        maskedPhone: response.data.maskedPhone,
        expiresInSeconds: response.data.expiresInSeconds || 300,
      };
    } catch (err) {
      this.logger.error(`Fayda OTP dispatch failed: ${err?.response?.data?.message || err.message}`);
      throw new BadRequestException('Unable to deliver Fayda verification OTP. Please verify National ID details.');
    }
  }

  /**
   * Verifies the OTP and fetches cryptographically verified Fayda eKYC demographics.
   */
  async verifyOtp(transactionId: string, otpCode: string, rawFin: string): Promise<FaydaKycResult> {
    const finHash = this.cryptoService.hashFin(rawFin);

    if (this.isSandbox) {
      const stored = this.mockOtpStore.get(transactionId);
      if (!stored) {
        throw new BadRequestException('Fayda OTP verification session expired or invalid');
      }

      if (stored.expiresAt < Date.now()) {
        this.mockOtpStore.delete(transactionId);
        throw new BadRequestException('Fayda OTP has expired. Please request a new code.');
      }

      // Allow either the simulated code '123456' or exact match
      if (otpCode !== '123456' && otpCode !== stored.otp) {
        throw new BadRequestException('Invalid Fayda OTP code entered');
      }

      // Cleanup used OTP
      this.mockOtpStore.delete(transactionId);

      // Return rich simulated demographic data compliant with Ethiopian Civil Registration
      const mockResult: FaydaKycResult = {
        finHash,
        fullNameEn: 'Abebe Bekele Tadesse',
        fullNameAm: 'አበበ በቀለ ታደሰ',
        phone: stored.phone || '+251911223344',
        email: 'abebe.bekele@ethiopia.gov.et',
        dateOfBirth: '1988-06-15T00:00:00.000Z',
        gender: 'Male',
        address: 'House No. 452, Woreda 03, Bole Subcity, Addis Ababa',
        region: 'Addis Ababa',
        subcity: 'Bole',
        woreda: '03',
        faydaTransactionId: transactionId,
        signatureBase64: Buffer.from(`MOCK_FAYDA_ASSERTION_${transactionId}_${Date.now()}`).toString('base64'),
      };

      this.logger.log(`[SANDBOX] Fayda OTP verified successfully for FIN hash: ${finHash.substring(0, 10)}...`);
      return mockResult;
    }

    // Production Fayda eKYC API Call
    try {
      const response = await this.httpClient.post('/identity/otp/verify', {
        clientId: this.clientId,
        transactionId,
        otpCode,
        finHash,
      });

      const { eKycData, signatureBase64 } = response.data;

      // Validate Fayda cryptographic signature
      const isValidSig = this.cryptoService.verifyFaydaSignature(
        JSON.stringify(eKycData),
        signatureBase64,
      );

      if (!isValidSig) {
        this.logger.error('Fayda eKYC assertion signature failed cryptographic validation');
        throw new InternalServerErrorException('Fayda cryptographic security assertion failed validation');
      }

      return {
        finHash,
        fullNameEn: eKycData.fullNameEn,
        fullNameAm: eKycData.fullNameAm,
        phone: eKycData.phoneNumber,
        email: eKycData.email,
        dateOfBirth: eKycData.dateOfBirth,
        gender: eKycData.gender,
        address: eKycData.address,
        region: eKycData.region,
        subcity: eKycData.subcity,
        woreda: eKycData.woreda,
        faydaTransactionId: transactionId,
        signatureBase64,
      };
    } catch (err) {
      if (err instanceof InternalServerErrorException || err instanceof BadRequestException) {
        throw err;
      }
      this.logger.error(`Fayda OTP verification failed: ${err?.response?.data?.message || err.message}`);
      throw new BadRequestException('Fayda identity verification rejected. Ensure OTP and FIN are correct.');
    }
  }
}
