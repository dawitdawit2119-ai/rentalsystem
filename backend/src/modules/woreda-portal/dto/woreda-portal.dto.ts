import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsOptional, IsEnum, IsInt, Min } from 'class-validator';
import { Type } from 'class-transformer';
import { ComplianceStatus, ContractStatus } from '@prisma/client';

export class RegisterContractDto {
  @ApiProperty({
    description: 'Contract UUID to officially register',
    example: '784e27f0-c556-42d8-9c59-fb47f3099955',
  })
  @IsString()
  @IsNotEmpty()
  contractId: string;

  @ApiPropertyOptional({
    description: 'Cadastre or Title Deed verification reference number from Woreda records',
    example: 'CAD-BOLE-03-99823',
  })
  @IsOptional()
  @IsString()
  cadastreReference?: string;

  @ApiPropertyOptional({
    description: 'Official registrar assessment notes',
    example: 'Ownership authenticated with Woreda Land Bureau. Rent escalation verified compliant with Proclamation 1320/2024.',
  })
  @IsOptional()
  @IsString()
  registrationNotes?: string;
}

export class RejectContractDto {
  @ApiProperty({
    description: 'Contract UUID to reject registration',
    example: '784e27f0-c556-42d8-9c59-fb47f3099955',
  })
  @IsString()
  @IsNotEmpty()
  contractId: string;

  @ApiProperty({
    description: 'Statutory basis or defect causing rejection',
    example: 'Property house number mismatch in Woreda cadastre records. Landlord title deed required.',
  })
  @IsString()
  @IsNotEmpty()
  rejectionReason: string;
}

export class WoredaFilterDto {
  @ApiPropertyOptional({ enum: ContractStatus })
  @IsOptional()
  @IsEnum(ContractStatus)
  status?: ContractStatus;

  @ApiPropertyOptional({ enum: ComplianceStatus })
  @IsOptional()
  @IsEnum(ComplianceStatus)
  complianceStatus?: ComplianceStatus;

  @ApiPropertyOptional({ default: 1 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  page?: number = 1;

  @ApiPropertyOptional({ default: 20 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  limit?: number = 20;
}
