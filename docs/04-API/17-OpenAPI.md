# 17 - OpenAPI 3.1

## Generation

NestJS generates the contract with `@nestjs/swagger`:

```typescript
const config = new DocumentBuilder()
  .setTitle('CBT Master AI API')
  .setDescription('Versioned REST API for CBT Master AI')
  .setVersion('1.0.0')
  .addBearerAuth({ type: 'http', scheme: 'bearer', bearerFormat: 'JWT' }, 'access-token')
  .addApiKey({ type: 'apiKey', in: 'header', name: 'X-Firebase-ID-Token' }, 'firebase-token')
  .build();

const document = SwaggerModule.createDocument(app, config, {
  deepScanRoutes: true,
});
SwaggerModule.setup('docs', app, document);
```

Expose interactive Swagger UI only in protected non-production environments or behind admin access. Publish the versioned JSON document to the artifact store for frontend and QA tooling.

## Requirements

Every route documents operation ID, tags, auth scheme, roles, path/query/body DTOs, success status, every declared error status, pagination metadata, and examples. Use `@ApiExtraModels` and `getSchemaPath` for the common success/error envelopes.

## CI Contract Checks

1. Generate OpenAPI from the application.
2. Validate with an OpenAPI 3.1 linter.
3. Detect undocumented routes and schemas.
4. Compare against the previous version for breaking changes.
5. Generate or update frontend clients only after review.
6. Run contract tests against the generated document.

The generated document is the executable source for client tooling; these Markdown pages explain policy and rationale. Any discrepancy is resolved in favor of the reviewed OpenAPI document and then corrected here.
