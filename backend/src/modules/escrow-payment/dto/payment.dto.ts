import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsEnum, IsNumber, IsOptional, Min, Max } from 'class-validator';
import { PaymentProvider } from '@prisma/client';

export class InitiateEscrowDto {
  @ApiProperty({
    description: 'Contract UUID to fund via Escrow',
    example: '784e27f0-c556-42d8-9c59-fb47f3099955',
  })
  @IsString()
  @IsNotEmpty()
  contractId: string;

  @ApiProperty({
    description: 'Selected Ethiopian payment provider',
    enum: PaymentProvider,
    example: PaymentProvider.CHAPA,
  })
  @IsEnum(PaymentProvider)
  provider: PaymentProvider;

  @ApiPropertyOptional({
    description: 'Optional return URL after checkout is finalized in gateway',
    example: 'http://localhost:5173/contracts/784e27f0/payment-success',
  })
  @IsOptional()
  @IsString()
  returnUrl?: string;
}

export class ConfirmHandoverDto {
  @ApiProperty({
    description: 'Contract UUID for which key/property handover is being confirmed',
    example: '784e27f0-c556-42d8-9c59-fb47f3099955',
  })
  @IsString()
  @IsNotEmpty()
  contractId: string;

  @ApiPropertyOptional({
    description: 'Property inspection notes',
    example: 'Keys received, electricity meter reading 4521 kWh, property in good condition.',
  })
  @IsOptional()
  @IsString()
  inspectionNotes?: string;

  @ApiPropertyOptional({
    description: 'Rating from 1 to 5 for initial condition upon handover',
    example: 5,
  })
  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(5)
  conditionRating?: number;
}

export class EscrowCalculationResultDto {
  monthlyRent: number;
  securityDeposit: number;
  platformFeePercent: number;
  platformFeeAmount: number;
  totalPayableAmount: number;
  currency: string;
}
