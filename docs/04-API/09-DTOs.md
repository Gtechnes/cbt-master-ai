# 09 - DTOs

DTOs are transport contracts, not Prisma types. Define them in the owning NestJS feature and annotate with `@ApiProperty`, `class-validator`, and `class-transformer`.

## Common DTOs

```typescript
export class CursorQueryDto {
  @IsOptional()
  @IsString()
  @MaxLength(512)
  cursor?: string;

  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit = 20;
}

export class IdempotentCommandDto {
  @IsString()
  @IsUUID()
  clientMutationId: string;
}
```

## Auth

```typescript
export class FirebaseExchangeDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  firebaseIdToken: string;
}

export class RefreshTokenDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  refreshToken: string;
}
```

## Practice

```typescript
export class StartAttemptDto {
  @IsEnum(AttemptType) type: AttemptType;
  @IsOptional() @IsUUID() examId?: string;
  @IsOptional() @IsUUID() subjectId?: string;
  @IsOptional() @IsUUID() topicId?: string;
  @IsInt() @Min(10) @Max(180) questionCount: number;
  @IsOptional() @IsInt() @Min(30) @Max(7200) durationSeconds?: number;
}

export class SubmitAnswerDto {
  @IsUUID() questionId: string;
  @IsOptional() @IsUUID() selectedOptionId?: string;
  @IsOptional() @IsInt() @Min(0) @Max(7200000) timeSpentMs?: number;
  @IsBoolean() flagged: boolean;
}
```

## Content Administration

```typescript
export class CreateQuestionDto {
  @IsUUID() subjectId: string;
  @IsUUID() topicId: string;
  @IsEnum(ExamSource) source: ExamSource;
  @IsEnum(Difficulty) difficulty: Difficulty;
  @IsString() @MinLength(1) @MaxLength(50000) text: string;
  @IsOptional() @IsString() @MaxLength(50000) explanation?: string;
  @ValidateNested({ each: true })
  @Type(() => QuestionOptionDto)
  @ArrayMinSize(4)
  @ArrayMaxSize(4)
  options: QuestionOptionDto[];
  @IsInt() @Min(0) @Max(3) correctOptionIndex: number;
}

export class QuestionOptionDto {
  @IsInt() @Min(0) @Max(3) position: number;
  @IsString() @MinLength(1) @MaxLength(10000) text: string;
}
```

## Response DTOs

Define `UserResponseDto`, `QuestionResponseDto`, `AttemptResponseDto`, `AttemptResultResponseDto`, and `PaginationMetaDto` explicitly. Omit database-only fields such as `deletedAt`, `tokenHash`, audit snapshots, and internal provider identifiers unless an admin contract documents them.
