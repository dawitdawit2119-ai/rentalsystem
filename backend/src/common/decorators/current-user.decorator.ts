import { createParamDecorator, ExecutionContext } from '@nestjs/common';

export interface AuthenticatedUser {
  id: string;
  finHash: string;
  fullNameEn: string;
  fullNameAm?: string;
  phone: string;
  role: string;
  woredaProfile?: {
    region: string;
    subcity: string;
    woreda: string;
    employeeId: string;
  };
}

export const CurrentUser = createParamDecorator(
  (data: keyof AuthenticatedUser | undefined, ctx: ExecutionContext) => {
    const request = ctx.switchToHttp().getRequest();
    const user = request.user;
    return data ? user?.[data] : user;
  },
);
