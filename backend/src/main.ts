import { NestFactory } from '@nestjs/core';
import { ValidationPipe, Logger } from '@nestjs/common';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';

async function bootstrap() {
  const logger = new Logger('Bootstrap');
  const app = await NestFactory.create(AppModule);

  // Global Request Validation
  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
      forbidNonWhitelisted: false,
      transformOptions: {
        enableImplicitConversion: true,
      },
    }),
  );

  // Cross-Origin Resource Sharing (CORS)
  app.enableCors({
    origin: '*',
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE,OPTIONS',
    credentials: true,
  });

  // Global API Prefix
  app.setGlobalPrefix('api/v1');

  // OpenAPI Swagger Documentation
  const config = new DocumentBuilder()
    .setTitle('Ethiopian Digital Rental Contract & Escrow Platform API')
    .setDescription(
      'Compliant with Rent Control and Registration Proclamation No. 1320/2024. ' +
        'Includes Fayda National Identity (FIN) eKYC, digital lease execution, escrow holding via Chapa & Telebirr, ' +
        'and Woreda Administration 30-day statutory registration portal.',
    )
    .setVersion('1.0.0')
    .addBearerAuth()
    .addTag('Authentication (Fayda National ID)')
    .addTag('Rental Contracts')
    .addTag('Escrow & Rent Payments')
    .addTag('Woreda Housing Administration Portal')
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('docs', app, document);

  const port = process.env.PORT || 3000;
  await app.listen(port);

  logger.log(`========================================================================`);
  logger.log(` Ethiopian Digital Rental & Escrow System running on port: ${port}`);
  logger.log(` Swagger Documentation available at: http://localhost:${port}/docs`);
  logger.log(` Proclamation No. 1320/2024 Registration Window: 30 Calendar Days`);
  logger.log(`========================================================================`);
}

bootstrap();
