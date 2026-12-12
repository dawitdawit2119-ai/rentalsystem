import { Controller, Post, Body, Get, UseGuards, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiTags, ApiOperation, ApiResponse, ApiBearerAuth } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import { RequestFaydaOtpDto, VerifyFaydaOtpDto, AuthResponseDto } from './dto/fayda-auth.dto';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { CurrentUser } from '../../common/decorators/current-user.decorator';

@ApiTags('Authentication (Fayda National ID)')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('fayda/request-otp')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Request Fayda National ID OTP',
    description: 'Generates and dispatches a 6-digit OTP code to the phone associated with the Fayda FIN.',
  })
  @ApiResponse({ status: 200, description: 'OTP dispatched successfully' })
  @ApiResponse({ status: 400, description: 'Invalid FIN or phone' })
  async requestOtp(@Body() dto: RequestFaydaOtpDto) {
    return this.authService.requestOtp(dto);
  }

  @Post('fayda/verify-login')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({
    summary: 'Verify Fayda OTP and Authenticate User',
    description: 'Verifies the OTP against Fayda identity authority, stores demographic KYC claims, and returns a JWT access token.',
  })
  @ApiResponse({ status: 200, type: AuthResponseDto })
  @ApiResponse({ status: 400, description: 'Invalid OTP or expired session' })
  async verifyOtpAndLogin(@Body() dto: VerifyFaydaOtpDto): Promise<AuthResponseDto> {
    return this.authService.verifyAndAuthenticate(dto);
  }

  @Get('me')
  @UseGuards(JwtAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({
    summary: 'Get Authenticated User Profile',
    description: 'Returns the authenticated profile, including role and Woreda official jurisdiction if applicable.',
  })
  @ApiResponse({ status: 200, description: 'User profile retrieved successfully' })
  async getProfile(@CurrentUser('id') userId: string) {
    return this.authService.getProfile(userId);
  }
}
