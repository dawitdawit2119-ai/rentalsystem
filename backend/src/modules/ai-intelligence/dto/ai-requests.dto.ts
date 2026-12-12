import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import {
  IsString,
  IsNotEmpty,
  IsNumber,
  IsOptional,
  Min,
  Max,
  IsEnum,
} from 'class-validator';

export class VerifyKartaDeedDto {
  @ApiProperty({
    description: 'Base64 encoded photo or secure S3 URL of the physical Title Deed (ካርታ)',
    example: 'data:image/jpeg;base64,/9j/4AAQSkZJRg...',
  })
  @IsString()
  @IsNotEmpty()
  deedImageBase64: string;

  @ApiProperty({
    description: 'Sub-city where property is located',
    example: 'Bole',
  })
  @IsString()
  @IsNotEmpty()
  subCity: string;

  @ApiProperty({
    description: 'Woreda where property is located',
    example: 'Woreda 03',
  })
  @IsString()
  @IsNotEmpty()
  woreda: string;

  @ApiPropertyOptional({
    description: 'Optional Property UUID to automatically attach verification status',
    example: '3fa85f64-5717-4562-b3fc-2c963f66afa6',
  })
  @IsOptional()
  @IsString()
  propertyId?: string;
}

export class ScanContractClausesDto {
  @ApiProperty({
    description: 'Monthly rent agreed upon in ETB',
    example: 25000,
  })
  @IsNumber()
  @Min(500)
  monthlyRent: number;

  @ApiProperty({
    description: 'Security deposit or advance demanded in ETB',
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
  durationMonths: number;

  @ApiProperty({
    description: 'Custom clauses or additional covenants drafted by the landlord (ተጨማሪ ውሎች)',
    example: 'ተከራይ የ 6 ወር ኪራይ በቅድሚያ መክፈል አለበት። በውሉ ወቅት የቤት ኪራይ በየ 6 ወሩ በ 20% ይጨምራል።',
  })
  @IsString()
  customClausesText: string;
}

export class AssessMarketRentAnomalyDto {
  @ApiProperty({
    description: 'Sub-city name (e.g. Bole, Yeka, Kirkos, Arada)',
    example: 'Bole',
  })
  @IsString()
  @IsNotEmpty()
  subCity: string;

  @ApiProperty({
    description: 'Woreda name or number',
    example: 'Woreda 03',
  })
  @IsString()
  @IsNotEmpty()
  woreda: string;

  @ApiProperty({
    description: 'Number of bedrooms',
    example: 3,
  })
  @IsNumber()
  @Min(0)
  bedrooms: number;

  @ApiProperty({
    description: 'Floor area in square meters',
    example: 120,
  })
  @IsNumber()
  @Min(10)
  areaSquareMeters: number;

  @ApiProperty({
    description: 'Declared monthly rent in ETB',
    example: 7500,
  })
  @IsNumber()
  @Min(100)
  declaredMonthlyRent: number;

  @ApiPropertyOptional({
    description: 'Property type: RESIDENTIAL, COMMERCIAL, STUDIO, VILLA',
    example: 'RESIDENTIAL',
  })
  @IsOptional()
  @IsString()
  propertyType?: string;
}

export class TriageVoiceDisputeDto {
  @ApiProperty({
    description: 'Base64 encoded audio string or audio file URL (.m4a, .mp3, .wav, .ogg)',
    example: 'data:audio/m4a;base64,GkXfo59ChoEBQveBAULygQ8...',
  })
  @IsString()
  @IsNotEmpty()
  audioBase64: string;

  @ApiProperty({
    description: 'Contract ID associated with this dispute',
    example: '784e27f0-c556-42d8-9c59-fb47f3099955',
  })
  @IsString()
  @IsNotEmpty()
  contractId: string;

  @ApiPropertyOptional({
    description: 'Optional audio duration in seconds',
    example: 45,
  })
  @IsOptional()
  @IsNumber()
  durationSeconds?: number;
}
