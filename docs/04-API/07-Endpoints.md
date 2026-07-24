# 07 - Endpoint Catalog

All paths below are relative to `/api/v1`. Unless marked Public, they require a backend JWT.

## Authentication and Users

| Method | Path             | Auth/Roles        | Status  |
| ------ | ---------------- | ----------------- | ------- |
| POST   | `/auth/exchange` | Firebase ID token | 200/201 |
| POST   | `/auth/refresh`  | Refresh token     | 200     |
| POST   | `/auth/logout`   | JWT               | 204     |
| GET    | `/auth/me`       | JWT               | 200     |
| GET    | `/users/me`      | JWT               | 200     |
| PATCH  | `/users/me`      | JWT               | 200     |
| DELETE | `/users/me`      | JWT               | 202     |
| POST   | `/devices`       | JWT               | 201     |
| PATCH  | `/devices/{id}`  | Owner             | 200     |
| DELETE | `/devices/{id}`  | Owner             | 204     |

## Catalog and Packs

| Method | Path                                | Auth/Roles | Status |
| ------ | ----------------------------------- | ---------- | ------ |
| GET    | `/exams`                            | Public/JWT | 200    |
| GET    | `/exams/{id}`                       | Public/JWT | 200    |
| GET    | `/subjects`                         | Public/JWT | 200    |
| GET    | `/subjects/{id}/topics`             | Public/JWT | 200    |
| GET    | `/questions`                        | JWT        | 200    |
| GET    | `/questions/{id}`                   | JWT        | 200    |
| GET    | `/question-packs`                   | JWT        | 200    |
| GET    | `/question-packs/{id}`              | JWT        | 200    |
| POST   | `/question-packs/{id}/download-url` | JWT        | 200    |

## Practice and Sync

| Method | Path                     | Auth/Roles         | Status  |
| ------ | ------------------------ | ------------------ | ------- |
| POST   | `/attempts`              | Student            | 201     |
| GET    | `/attempts`              | Owner/Admin        | 200     |
| GET    | `/attempts/{id}`         | Owner/Admin        | 200     |
| PATCH  | `/attempts/{id}`         | Owner, in progress | 200     |
| POST   | `/attempts/{id}/answers` | Owner, in progress | 201/200 |
| POST   | `/attempts/{id}/submit`  | Owner              | 200     |
| POST   | `/attempts/{id}/abandon` | Owner              | 204     |
| POST   | `/sync/mutations`        | Owner              | 202/200 |
| GET    | `/sync/mutations`        | Owner              | 200     |

## Analytics and AI

| Method | Path                              | Auth/Roles             | Status  |
| ------ | --------------------------------- | ---------------------- | ------- |
| GET    | `/analytics/dashboard`            | Owner                  | 200     |
| GET    | `/analytics/trends`               | Owner                  | 200     |
| GET    | `/analytics/topics`               | Owner                  | 200     |
| POST   | `/analytics/events`               | Owner/anonymous device | 202     |
| GET    | `/ai/recommendations`             | Student                | 200     |
| POST   | `/ai/recommendations/{id}/events` | Owner                  | 202     |
| GET    | `/ai/study-plans`                 | Student                | 200     |
| POST   | `/ai/study-plans`                 | Student                | 202/201 |

## Subscriptions and Notifications

| Method | Path                       | Auth/Roles | Status |
| ------ | -------------------------- | ---------- | ------ |
| GET    | `/subscriptions/me`        | Owner      | 200    |
| POST   | `/subscriptions/restore`   | Owner      | 202    |
| GET    | `/notifications`           | Owner      | 200    |
| POST   | `/notifications/{id}/read` | Owner      | 204    |

## Administration

| Method | Path                                  | Auth/Roles    | Status |
| ------ | ------------------------------------- | ------------- | ------ |
| GET    | `/admin/users`                        | ADMIN/SUPPORT | 200    |
| PATCH  | `/admin/users/{id}/status`            | ADMIN         | 200    |
| POST   | `/admin/questions`                    | ADMIN/SME     | 201    |
| PATCH  | `/admin/questions/{id}`               | ADMIN/SME     | 200    |
| POST   | `/admin/questions/{id}/submit-review` | ADMIN/SME     | 200    |
| POST   | `/admin/questions/{id}/approve`       | ADMIN/SME     | 200    |
| POST   | `/admin/questions/{id}/publish`       | ADMIN         | 200    |
| POST   | `/admin/question-imports`             | ADMIN/SME     | 202    |
| GET    | `/admin/audit-events`                 | ADMIN/SUPPORT | 200    |

## Health and Operations

| Method | Path              | Auth/Roles      | Status  |
| ------ | ----------------- | --------------- | ------- |
| GET    | `/health/live`    | Public/internal | 200     |
| GET    | `/health/ready`   | Internal        | 200/503 |
| GET    | `/health/version` | Public          | 200     |
