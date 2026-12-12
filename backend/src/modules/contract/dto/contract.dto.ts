import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsNotEmpty,
  IsString,
  IsNumber,
  IsDateString,
  IsOptional,
  Min,
  IsObject,
  Length,
} from 'class-validator';

export class CreateContractDraftDto {
  @ApiProperty({
    description: 'Property UUID to lease',
    example: '6f7b3112-9cbb-469b-8eef-64b553e16b92',
  })
  @IsString()
  @IsNotEmpty()
  propertyId: string;

  @ApiProperty({
    description: 'Tenant registered phone number (or Fayda FIN) to attach as lessee',
    example: '+251911223344',
  })
  @IsString()
  @IsNotEmpty()
  tenantIdentifier: string;

  @ApiProperty({
    description: 'Agreed monthly rent amount in ETB',
    example: 25000,
  })
  @IsNumber()
  @Min(500)
  rentAmount: number;

  @ApiProperty({
    description: 'Security deposit amount in ETB (capped at max 2 months monthly rent under Proclamation 1320/2024)',
    example: 50000,
  })
  @IsNumber()
  @Min(0)
  securityDeposit: number;

  @ApiProperty({
    description: 'Lease duration in months',
    example: 12,
  })
  @IsNumber()
  @Min(1)
  leaseDurationMonths: number;

  @ApiProperty({
    description: 'Lease commencement date (ISO)',
    example: '2024-12-01T00:00:00.000Z',
  })
  @IsDateString()
  startDate: string;

  @ApiProperty({
    description: 'Lease termination date (ISO)',
    example: '2025-11-30T00:00:00.000Z',
  })
  @IsDateString()
  endDate: string;

  @ApiPropertyOptional({
    description: 'Specific terms or customized lease clauses',
    example: 'Premises exclusively for residential purposes. No subletting without lessor written consent.',
  })
  @IsOptional()
  @IsString()
  termsAndConditions?: string;

  @ApiPropertyOptional({
    description: 'Utility payment allocation (water, electricity, waste collection, compound maintenance)',
    example: { water: 'Tenant', electricity: 'Tenant', waste: 'Landlord', compound: 'Shared' },
  })
  @IsOptional()
  @IsObject()
  utilityResponsibilities?: Record<string, string>;
}

export class SignContractWithOtpDto {
  @ApiProperty({
    description: 'Fayda eKYC transaction ID received from OTP dispatch',
    example: 'fayda-tx-1710789000-xyz987',
  })
  @IsString()
  @IsNotEmpty()
  transactionId: string;

  @ApiProperty({
    description: '6-digit SMS OTP received from Fayda National Identity Authority',
    example: '123456',
  })
  @IsString()
  @Length(6, 6)
  otpCode: string;

  @ApiProperty({
    description: 'Signer Fayda National ID (FIN) number',
    example: 'ET-FIN-123456789012',
  })
  @IsString()
  @IsNotEmpty()
  fin: string;
}
