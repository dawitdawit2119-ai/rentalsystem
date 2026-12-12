import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsNotEmpty, IsString, IsEnum, IsOptional, Matches, Length } from 'class-validator';
import { UserRole } from '@prisma/client';

export class RequestFaydaOtpDto {
  @ApiProperty({
    description: '12 or 16-digit Fayda Identification Number (FIN)',
    example: 'ET-FIN-123456789012',
  })
  @IsString()
  @IsNotEmpty()
  fin: string;

  @ApiProperty({
    description: 'Registered Ethiopian mobile phone number (Telebirr/Ethio Telecom)',
    example: '+251911223344',
  })
  @IsString()
  @IsNotEmpty()
  @Matches(/^(\+251|0)9[0-9]{8}$/, {
    message: 'Phone must be a valid Ethiopian mobile number (e.g., +251911223344 or 0911223344)',
  })
  phone: string;
}

export class VerifyFaydaOtpDto {
  @ApiProperty({
    description: 'Transaction ID received from request-otp step',
    example: 'fayda-tx-1710789000-abc123',
  })
  @IsString()
  @IsNotEmpty()
  transactionId: string;

  @ApiProperty({
    description: '6-digit OTP received via SMS from Fayda Identity Authority',
    example: '123456',
  })
  @IsString()
  @Length(6, 6, { message: 'OTP must be exactly 6 digits' })
  otpCode: string;

  @ApiProperty({
    description: 'Raw Fayda Identification Number used to initialize request',
    example: 'ET-FIN-123456789012',
  })
  @IsString()
  @IsNotEmpty()
  fin: string;

  @ApiPropertyOptional({
    description: 'Target platform role',
    enum: UserRole,
    default: UserRole.TENANT,
  })
  @IsOptional()
  @IsEnum(UserRole)
  role?: UserRole = UserRole.TENANT;

  @ApiPropertyOptional({
    description: 'Region (required if role is WOREDA_OFFICIAL)',
    example: 'Addis Ababa',
  })
  @IsOptional()
  @IsString()
  region?: string;

  @ApiPropertyOptional({
    description: 'Subcity (required if role is WOREDA_OFFICIAL)',
    example: 'Bole',
  })
  @IsOptional()
  @IsString()
  subcity?: string;

  @ApiPropertyOptional({
    description: 'Woreda number (required if role is WOREDA_OFFICIAL)',
    example: '03',
  })
  @IsOptional()
  @IsString()
  woreda?: string;

  @ApiPropertyOptional({
    description: 'Government Official ID (required if role is WOREDA_OFFICIAL)',
    example: 'GOV-BOLE-03-OFFICER-44',
  })
  @IsOptional()
  @IsString()
  employeeId?: string;
}

export class AuthResponseDto {
  @ApiProperty()
  accessToken: string;

  @ApiProperty()
  user: {
    id: string;
    finHash: string;
    fullNameEn: string;
    fullNameAm?: string;
    phone: string;
    email?: string;
    role: UserRole;
    isVerified: boolean;
    woredaJurisdiction?: {
      region: string;
      subcity: string;
      woreda: string;
      employeeId: string;
    };
  };
}
