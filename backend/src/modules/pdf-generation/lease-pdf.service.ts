import { Injectable, Logger } from '@nestjs/common';
import { PDFDocument, rgb, StandardFonts } from 'pdf-lib';
import * as crypto from 'crypto';
import { ConfigService } from '@nestjs/config';
import { QrCodeService } from './qr-code.service';
import { PROCLAMATION_1320_2024 } from '../../common/constants/proclamation.constants';

export interface LeaseContractPdfData {
  contractId: string;
  contractNumber: string;
  landlord: {
    fullNameEn: string;
    fullNameAm?: string;
    phone: string;
    finHash: string;
  };
  tenant: {
    fullNameEn: string;
    fullNameAm?: string;
    phone: string;
    finHash: string;
  };
  property: {
    propertyType: string;
    region: string;
    subcity: string;
    woreda: string;
    houseNumber: string;
    bedrooms: number;
    bathrooms: number;
    titleDeedNumber?: string;
  };
  financials: {
    monthlyRent: number;
    securityDeposit: number;
    platformFee: number;
    currency: string;
  };
  terms: {
    leaseDurationMonths: number;
    startDate: string;
    endDate: string;
    signedAt?: string;
    registeredAt?: string;
    registrationNumber?: string;
    woredaOfficialName?: string;
  };
  signatures: Array<{
    role: string;
    signerName: string;
    finHash: string;
    signatureHash: string;
    signedAt: string;
    otpTransactionId: string;
  }>;
}

export interface GeneratedPdfResult {
  pdfBuffer: Buffer;
  pdfHash: string;
  verificationUrl: string;
}

@Injectable()
export class LeasePdfService {
  private readonly logger = new Logger(LeasePdfService.name);
  private readonly verificationBaseUrl: string;

  constructor(
    private readonly configService: ConfigService,
    private readonly qrCodeService: QrCodeService,
  ) {
    this.verificationBaseUrl = this.configService.get<string>(
      'VERIFICATION_BASE_URL',
      'https://rentals.gov.et/verify-contract',
    );
  }

  /**
   * Generates a fully certified, bilingual Ethiopian Rental Agreement PDF document.
   */
  async generateLeaseAgreementPdf(data: LeaseContractPdfData): Promise<GeneratedPdfResult> {
    this.logger.log(`Generating certified lease PDF for contract: ${data.contractNumber}`);

    const pdfDoc = await PDFDocument.create();

    // Standard high-contrast typography
    const fontBold = await pdfDoc.embedFont(StandardFonts.HelveticaBold);
    const fontRegular = await pdfDoc.embedFont(StandardFonts.Helvetica);
    const fontOblique = await pdfDoc.embedFont(StandardFonts.HelveticaOblique);

    // Color palette
    const navyPrimary = rgb(0.06, 0.16, 0.26);
    const greenAccent = rgb(0.08, 0.45, 0.25);
    const darkSlate = rgb(0.18, 0.22, 0.27);
    const lightGrey = rgb(0.94, 0.95, 0.96);
    const borderGrey = rgb(0.8, 0.82, 0.85);

    // --------------------------------------------------------------------------
    // PAGE 1: Principal Lease Terms & Statutory Compliance
    // --------------------------------------------------------------------------
    const page1 = pdfDoc.addPage([595.28, 841.89]); // A4 Size in points
    const { width, height } = page1.getSize();

    // Official Header Banner
    page1.drawRectangle({
      x: 30,
      y: height - 100,
      width: width - 60,
      height: 70,
      color: navyPrimary,
    });

    page1.drawText('FEDERAL DEMOCRATIC REPUBLIC OF ETHIOPIA', {
      x: 45,
      y: height - 52,
      size: 11,
      font: fontBold,
      color: rgb(1, 1, 1),
    });

    page1.drawText('RESIDENTIAL LEASE AGREEMENT / የመኖሪያ ቤት ኪራይ ውል', {
      x: 45,
      y: height - 68,
      size: 13,
      font: fontBold,
      color: rgb(0.9, 0.85, 0.4),
    });

    page1.drawText(`Enacted pursuant to Rent Control & Registration Proclamation No. ${PROCLAMATION_1320_2024.PROCLAMATION_NUMBER}`, {
      x: 45,
      y: height - 85,
      size: 8,
      font: fontRegular,
      color: rgb(0.85, 0.9, 0.95),
    });

    // Reference Bar
    let cursorY = height - 125;
    page1.drawRectangle({
      x: 30,
      y: cursorY - 5,
      width: width - 60,
      height: 22,
      color: lightGrey,
      borderColor: borderGrey,
      borderWidth: 1,
    });

    page1.drawText(`CONTRACT NO: ${data.contractNumber}`, {
      x: 40,
      y: cursorY,
      size: 9,
      font: fontBold,
      color: navyPrimary,
    });

    const executionDate = data.terms.signedAt ? new Date(data.terms.signedAt).toLocaleDateString() : 'PENDING SIGNATURE';
    page1.drawText(`EXECUTION DATE: ${executionDate}`, {
      x: 380,
      y: cursorY,
      size: 9,
      font: fontBold,
      color: navyPrimary,
    });

    // SECTION 1: Contracting Parties
    cursorY -= 35;
    this.drawSectionHeader(page1, '1. CONTRACTING PARTIES / የተዋዋይ ወገኖች መረጃ', cursorY, width, fontBold, greenAccent);

    cursorY -= 20;
    // Landlord Box
    page1.drawRectangle({
      x: 30,
      y: cursorY - 55,
      width: (width - 70) / 2,
      height: 65,
      borderColor: borderGrey,
      borderWidth: 1,
    });

    page1.drawText('LESSOR (LANDLORD / አከራይ):', { x: 40, y: cursorY - 2, size: 8, font: fontBold, color: navyPrimary });
    page1.drawText(`Name: ${data.landlord.fullNameEn}`, { x: 40, y: cursorY - 16, size: 8, font: fontRegular, color: darkSlate });
    if (data.landlord.fullNameAm) {
      page1.drawText(`ስም: ${data.landlord.fullNameAm}`, { x: 40, y: cursorY - 28, size: 8, font: fontRegular, color: darkSlate });
    }
    page1.drawText(`Phone: ${data.landlord.phone}`, { x: 40, y: cursorY - 40, size: 8, font: fontRegular, color: darkSlate });
    page1.drawText(`Fayda FIN Hash: ${data.landlord.finHash.substring(0, 16)}...`, { x: 40, y: cursorY - 52, size: 7, font: fontOblique, color: greenAccent });

    // Tenant Box
    const tenantBoxX = 40 + (width - 70) / 2;
    page1.drawRectangle({
      x: tenantBoxX - 10,
      y: cursorY - 55,
      width: (width - 70) / 2,
      height: 65,
      borderColor: borderGrey,
      borderWidth: 1,
    });

    page1.drawText('LESSEE (TENANT / ተከራይ):', { x: tenantBoxX, y: cursorY - 2, size: 8, font: fontBold, color: navyPrimary });
    page1.drawText(`Name: ${data.tenant.fullNameEn}`, { x: tenantBoxX, y: cursorY - 16, size: 8, font: fontRegular, color: darkSlate });
    if (data.tenant.fullNameAm) {
      page1.drawText(`ስም: ${data.tenant.fullNameAm}`, { x: tenantBoxX, y: cursorY - 28, size: 8, font: fontRegular, color: darkSlate });
    }
    page1.drawText(`Phone: ${data.tenant.phone}`, { x: tenantBoxX, y: cursorY - 40, size: 8, font: fontRegular, color: darkSlate });
    page1.drawText(`Fayda FIN Hash: ${data.tenant.finHash.substring(0, 16)}...`, { x: tenantBoxX, y: cursorY - 52, size: 7, font: fontOblique, color: greenAccent });

    // SECTION 2: Demised Premises & Property Details
    cursorY -= 80;
    this.drawSectionHeader(page1, '2. DEMISED PREMISES / የኪራይ ቤቱ ዝርዝር', cursorY, width, fontBold, greenAccent);

    cursorY -= 18;
    const propDetails = [
      `Location: Region: ${data.property.region} | Subcity: ${data.property.subcity} | Woreda: ${data.property.woreda} | House No: ${data.property.houseNumber}`,
      `Property Type: ${data.property.propertyType} | Bedrooms: ${data.property.bedrooms} | Bathrooms: ${data.property.bathrooms}`,
      `Title Deed / Certificate Reference: ${data.property.titleDeedNumber || 'Verified in Woreda Cadastre'}`,
    ];

    propDetails.forEach((line) => {
      page1.drawText(`• ${line}`, { x: 40, y: cursorY, size: 8, font: fontRegular, color: darkSlate });
      cursorY -= 13;
    });

    // SECTION 3: Financial & Escrow Provisions (Proclamation 1320/2024 Compliant)
    cursorY -= 15;
    this.drawSectionHeader(page1, '3. RENTAL TERMS & ESCROW PROVISIONS / የኪራይ ክፍያ እና የኤስክሮው ስምምነት', cursorY, width, fontBold, greenAccent);

    cursorY -= 18;
    page1.drawText(`• Agreed Monthly Rent: ETB ${data.financials.monthlyRent.toLocaleString()} per month`, {
      x: 40,
      y: cursorY,
      size: 8,
      font: fontBold,
      color: darkSlate,
    });
    cursorY -= 13;

    page1.drawText(
      `• Statutory Security Deposit: ETB ${data.financials.securityDeposit.toLocaleString()} (Strictly capped at max 2 months per Art. 8 of Proclamation 1320/2024)`,
      { x: 40, y: cursorY, size: 8, font: fontRegular, color: darkSlate },
    );
    cursorY -= 13;

    page1.drawText(
      `• Platform Escrow Guarantee: First month rent + deposit held in digital escrow until physical property handover inspection.`,
      { x: 40, y: cursorY, size: 8, font: fontRegular, color: darkSlate },
    );
    cursorY -= 13;

    page1.drawText(
      `• Lease Period: ${data.terms.leaseDurationMonths} Months (Commencing ${data.terms.startDate} until ${data.terms.endDate})`,
      { x: 40, y: cursorY, size: 8, font: fontRegular, color: darkSlate },
    );
    cursorY -= 20;

    // SECTION 4: Mandatory Statutory Clauses under Proclamation 1320/2024
    this.drawSectionHeader(page1, '4. STATUTORY COVENANTS / የህግ ግዴታዎች (አዋጅ ቁጥር 1320/2016)', cursorY, width, fontBold, greenAccent);

    cursorY -= 18;
    const statutoryClauses = [
      '1. Mandatory 30-Day Woreda Registration: Under Articles 4 & 6 of Proclamation 1320/2024, this lease agreement must be officially recorded and sealed with the relevant Woreda Administration within exactly thirty (30) calendar days from the execution date.',
      '2. Rent Increase Prohibition: In accordance with statutory rent controls, arbitrary rent escalations during the active term are strictly prohibited unless officially gazetted and authorized by the regulatory council.',
      '3. Termination & Notice: Eviction may strictly proceed upon valid statutory grounds with a minimum of ninety (90) calendar days advance formal notice.',
      '4. Digital Identity & Legal Integrity: Both parties verified their binding legal capacity using cryptographic Fayda National ID (FIN) OTP authentication under the Ethiopian Digital Signature proclamation.',
    ];

    statutoryClauses.forEach((clause) => {
      page1.drawText(clause, {
        x: 40,
        y: cursorY,
        size: 7.5,
        font: fontRegular,
        color: darkSlate,
        maxWidth: width - 80,
        lineHeight: 9.5,
      });
      cursorY -= 24;
    });

    // --------------------------------------------------------------------------
    // PAGE 2: Digital Signatures, Woreda Registration Seal & QR Verification
    // --------------------------------------------------------------------------
    const page2 = pdfDoc.addPage([595.28, 841.89]);

    // Page 2 Header
    page2.drawRectangle({
      x: 30,
      y: height - 70,
      width: width - 60,
      height: 40,
      color: navyPrimary,
    });

    page2.drawText('CRYPTOGRAPHIC AUDIT TRAIL & WOREDA REGISTRATION SEAL', {
      x: 45,
      y: height - 48,
      size: 10,
      font: fontBold,
      color: rgb(1, 1, 1),
    });

    let p2Y = height - 95;

    // Signatures Summary Box
    this.drawSectionHeader(page2, 'DIGITAL EXECUTION RECORD / የኤሌክትሮኒክ ፊርማ ማረጋገጫ', p2Y, width, fontBold, greenAccent);
    p2Y -= 20;

    for (const sig of data.signatures) {
      page2.drawRectangle({
        x: 30,
        y: p2Y - 45,
        width: width - 60,
        height: 42,
        borderColor: borderGrey,
        borderWidth: 1,
        color: lightGrey,
      });

      page2.drawText(`Signer Role: ${sig.role} | Name: ${sig.signerName}`, {
        x: 40,
        y: p2Y - 12,
        size: 8,
        font: fontBold,
        color: navyPrimary,
      });

      page2.drawText(`Fayda OTP Tx: ${sig.otpTransactionId} | Timestamp: ${sig.signedAt}`, {
        x: 40,
        y: p2Y - 24,
        size: 7.5,
        font: fontRegular,
        color: darkSlate,
      });

      page2.drawText(`Digital Signature Digest: ${sig.signatureHash}`, {
        x: 40,
        y: p2Y - 36,
        size: 6.5,
        font: fontOblique,
        color: greenAccent,
      });

      p2Y -= 55;
    }

    // Woreda Official Registration Seal Area
    p2Y -= 15;
    this.drawSectionHeader(page2, 'WOREDA ADMINISTRATION CERTIFICATION / የወረዳ አስተዳደር የምስክር ወረቀት', p2Y, width, fontBold, greenAccent);
    p2Y -= 20;

    page2.drawRectangle({
      x: 30,
      y: p2Y - 140,
      width: width - 60,
      height: 140,
      borderColor: greenAccent,
      borderWidth: 1.5,
      color: rgb(0.97, 0.99, 0.97),
    });

    const isRegistered = !!data.terms.registrationNumber;
    const regStatusText = isRegistered
      ? 'STATUS: REGISTERED & COMPLIANT WITH PROCLAMATION 1320/2024'
      : 'STATUS: PENDING WOREDA OFFICIAL STAMP & REGISTRATION (WITHIN 30-DAY STATUTORY DEADLINE)';

    page2.drawText(regStatusText, {
      x: 45,
      y: p2Y - 20,
      size: 9,
      font: fontBold,
      color: isRegistered ? greenAccent : rgb(0.8, 0.4, 0.1),
    });

    page2.drawText(`Registration Seal No: ${data.terms.registrationNumber || 'PENDING ASSIGNMENT'}`, {
      x: 45,
      y: p2Y - 38,
      size: 8.5,
      font: fontBold,
      color: darkSlate,
    });

    page2.drawText(`Registered At: ${data.terms.registeredAt || 'PENDING'}`, {
      x: 45,
      y: p2Y - 52,
      size: 8,
      font: fontRegular,
      color: darkSlate,
    });

    page2.drawText(`Attesting Officer: ${data.terms.woredaOfficialName || 'Subcity / Woreda Housing Bureau Registrar'}`, {
      x: 45,
      y: p2Y - 66,
      size: 8,
      font: fontRegular,
      color: darkSlate,
    });

    page2.drawText('Official Seal & Authentication Stamp:', {
      x: 45,
      y: p2Y - 85,
      size: 8,
      font: fontBold,
      color: navyPrimary,
    });

    // Verification URL & Dynamic QR Code
    const verificationUrl = `${this.verificationBaseUrl}/${data.contractId}`;
    const qrBuffer = await this.qrCodeService.generateQrCodeBuffer(verificationUrl);
    const qrImage = await pdfDoc.embedPng(qrBuffer);

    // Place QR code on the right side of the certificate box
    page2.drawImage(qrImage, {
      x: width - 170,
      y: p2Y - 130,
      width: 110,
      height: 110,
    });

    page2.drawText('Scan QR to verify live status on National Registry', {
      x: 45,
      y: p2Y - 125,
      size: 7,
      font: fontOblique,
      color: darkSlate,
    });

    // Document Integrity Footer
    const tempBytes = await pdfDoc.save();
    const pdfHash = crypto.createHash('sha256').update(tempBytes).digest('hex');

    page2.drawText(`Document SHA-256 Digest: ${pdfHash}`, {
      x: 30,
      y: 25,
      size: 6.5,
      font: fontRegular,
      color: rgb(0.5, 0.5, 0.5),
    });

    page2.drawText('Page 2 of 2 | Verified Rental Contract Platform', {
      x: width - 200,
      y: 25,
      size: 7,
      font: fontRegular,
      color: rgb(0.5, 0.5, 0.5),
    });

    // Finalize PDF bytes
    const finalBytes = await pdfDoc.save();
    const finalBuffer = Buffer.from(finalBytes);

    return {
      pdfBuffer: finalBuffer,
      pdfHash,
      verificationUrl,
    };
  }

  private drawSectionHeader(
    page: any,
    title: string,
    y: number,
    pageWidth: number,
    font: any,
    color: any,
  ) {
    page.drawText(title, {
      x: 30,
      y,
      size: 8.5,
      font,
      color,
    });

    page.drawLine({
      start: { x: 30, y: y - 4 },
      end: { x: pageWidth - 30, y: y - 4 },
      thickness: 0.75,
      color,
    });
  }
}
