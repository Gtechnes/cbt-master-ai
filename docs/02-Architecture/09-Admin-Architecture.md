# 09-Admin Architecture

## Overview

The admin dashboard is built with Next.js App Router and serves as the content management interface for subject matter experts (SMEs) and administrators. It provides question CRUD, publish workflow management, user analytics, and system monitoring.

---

## Architecture Overview

### Tech Stack

| Layer             | Technology                   | Purpose                                               |
| ----------------- | ---------------------------- | ----------------------------------------------------- |
| **Framework**     | Next.js 14 (App Router)      | SSR, ISR, API routes, file-based routing              |
| **Language**      | TypeScript                   | Type safety shared with NestJS backend                |
| **UI Components** | shadcn/ui + Tailwind CSS     | Accessible, customizable component library            |
| **Charts**        | Recharts                     | Analytics visualization                               |
| **State**         | Zustand                      | Client-side state management                          |
| **Data Fetching** | TanStack Query (React Query) | Server-state; caching, refetching, optimistic updates |
| **Form Handling** | React Hook Form + Zod        | Type-safe form validation                             |
| **Auth**          | NextAuth.js (Auth.js v5)     | Session-based auth for admin routes                   |
| **Styling**       | Tailwind CSS                 | Utility-first CSS                                     |
| **Testing**       | Jest + React Testing Library | Unit + integration tests                              |

### Deployment Target

The admin dashboard is deployed as a static Next.js app on AWS S3 + CloudFront with SSR handled by a lightweight Next.js server on the same ECS Fargate cluster as the backend (or separate ECS service for isolation).

```mermaid
graph TB
    subgraph "Admin Dashboard Deployment"
        AdminBuild["Next.js Build (static + server bundles)"]
        S3["S3 Bucket (admin.cbtmasterai.com)"]
        CF["CloudFront Distribution"]
        NextServer["Next.js Server<br/>(ECS Fargate)"]

        AdminBuilDD -->|"Upload build artifacts"| S3
        S3 --> CF
        CF -->|"Static assets"| AdminUsers["Admin Users (Browser)"]
        CF -->|"/api/*" routes| NextServer
        NextServer -->|REST API calls| BackendAPI["NestJS Backend"]
    end
```

---

## Page Structure (App Router)

```
/app/
├── layout.tsx              # Root layout with providers, toast, global styles
├── page.tsx                 # Login page
│
├── dashboard/
│   ├── layout.tsx           # Dashboard shell (sidebar + header)
│   ├── page.tsx             # Overview dashboard (stats cards, charts)
│   ├── questions/
│   │   ├── page.tsx         # Question list table (filterable, searchable)
│   │   ├── [id]/
│   │   │   └── page.tsx     # Question detail/edit page
│   │   ├── upload/
│   │   │   └── page.tsx     # Bulk CSV upload with validation feedback
│   │   └── workflow/
│   │       └── page.tsx     # Publish workflow dashboard (status board)
│   │
│   ├── users/
│   │   ├── page.tsx         # User list with search and filters
│   │   └── [id]/
│   │       └── page.tsx     # User detail (scores, attempts, subscription)
│   │
│   ├── analytics/
│   │   ├── page.tsx         # System-wide analytics dashboard
│   │   ├── users/
│   │   │   └── page.tsx     # User engagement metrics
│   │   ├── questions/
│   │   │   └── page.tsx     # Question bank analytics
│   │   └── revenue/
│   │       └── page.tsx     # Revenue and subscription metrics
│   │
│   ├── settings/
│   │   ├── page.tsx         # App configuration (feature flags, etc.)
│   │   └── security/
│   │       └── page.tsx     # Admin security settings (IP whitelist, 2FA)
│   │
│   └── notifications/
│       └── page.tsx         # Admin notification center
│
├── api/
│   ├── auth/[...nextauth]/route.ts   # NextAuth.js API routes
│   ├── questions/route.ts            # Proxy to NestJS backend
│   ├── users/route.ts                # Proxy to NestJS backend
│   ├── analytics/route.ts            # Proxy to NestJS backend
│   └── admin/route.ts                # Proxy to NestJS admin module
│
└── middleware.ts              # Auth guard for protected routes
```

---

## Middleware and Auth Guard

```typescript
// middleware.ts
import { withAuth } from 'next-auth/middleware';

export default withAuth({
  pages: {
    signIn: '/login',
    error: '/login',
  },
  callbacks: {
    authorized: ({ token }) => {
      // Only allow users with role 'admin' or 'sme'
      return token?.role === 'admin' || token?.role === 'sme';
    },
  },
});

export const config = {
  matcher: ['/dashboard/:path*', '/api/:path*'],
};
```

---

## Data Fetching Pattern (Server Components)

```typescript
// app/dashboard/page.tsx (Server Component)
import { getDashboardStats } from '@/lib/admin-api';
import { StatsCards } from '@/components/stats-cards';
import { EngagementChart } from '@/components/engagement-chart';

export const revalidate = 300; // ISR: revalidate every 5 minutes

export default async function DashboardPage() {
  const stats = await getDashboardStats();

  return (
    <main className="container mx-auto p-6">
      <h1 className="text-2xl font-bold">Admin Dashboard</h1>
      <StatsCards stats={stats} />
      <EngagementChart data={stats.userEngagement} />
    </main>
  );
}
```

### Client Components for Interactive Features

```typescript
// app/questions/question-list.tsx (Client Component)
'use client';
import { useQuery } from '@tanstack/react-query';
import { QuestionTable } from '@/components/question-table';
import { QuestionFilters } from '@/components/question-filters';

export function QuestionListClient() {
  const { data, isLoading } = useQuery({
    queryKey: ['admin-questions', filters],
    queryFn: () => fetch('/api/questions').then(res => res.json()),
    refetchInterval: 30000, // Auto-refresh every 30 seconds
  });

  if (isLoading) return <LoadingSkeleton />;
  return <QuestionTable data={data} />;
}
```

---

## Admin API Routes (Proxy to NestJS)

```typescript
// app/api/questions/route.ts
import { NextRequest, NextResponse } from 'next/server';

export async function GET(request: NextRequest) {
  const { searchParams } = new URL(request.url);
  const params = new URLSearchParams(searchParams);

  const response = await fetch(`${process.env.BACKEND_URL}/api/v1/questions?${params}`, {
    headers: {
      Authorization: `Bearer ${request.headers.get('authorization')?.replace('Bearer ', '')}`,
      'Content-Type': 'application/json',
    },
    next: { tags: ['questions'] },
  });

  if (!response.ok) {
    return NextResponse.json({ error: 'Failed to fetch questions' }, { status: response.status });
  }

  const data = await response.json();
  return NextResponse.json(data);
}
```

---

## Security Considerations for Admin Dashboard

| Concern            | Mitigation                                                                                                 |
| ------------------ | ---------------------------------------------------------------------------------------------------------- |
| **Authentication** | NextAuth.js with JWT session; admin routes are server-side protected in middleware                         |
| **Authorization**  | Role-based: `admin` has full access; `sme` can only review questions; enforced server-side and client-side |
| **CSRF**           | NextAuth.js handles CSRF tokens automatically                                                              |
| **XSS**            | React auto-escapes all user-generated content; Zod validates all form inputs server-side                   |
| **RBAC**           | NestJS `AdminGuard` restricts `/api/v1/admin/**` endpoints                                                 |
| **IP Whitelist**   | Admin panel accessible only from office VPN IPs (configurable via environment variable)                    |
| **2FA**            | Admin access requires TOTP 2FA for the NestJS backend API layer; Frontend session uses JWT                 |
| **Audit Log**      | All admin actions (question CRUD, user management) are logged with actor ID, timestamp, and action details |
| **Data Export**    | Admin can export user data (GDPR compliance) and question bank (CSV)                                       |

---

## Admin UI Key Components

### Dashboard Views

| View                | Components                                                     | Data Source                   |
| ------------------- | -------------------------------------------------------------- | ----------------------------- |
| **Overview**        | Stats cards, growth chart, active users, recent activity       | `/api/v1/analytics/dashboard` |
| **Questions**       | Filterable table, upload button, workflow status board         | `/api/v1/questions` (admin)   |
| **Question Editor** | Rich text editor, difficulty selector, topic dropdown, preview | `/api/v1/questions-admin`     |
| **Users**           | Search table, export CSV, filter by subscription status        | `/api/v1/admin/users`         |
| **Analytics**       | Line charts, bar charts, heatmaps                              | `/api/v1/analytics/*`         |
| **Settings**        | Feature flags, notification preferences                        | `/api/v1/admin/settings`      |

### Question Editor UI Components

```
┌─────────────────────────────────────────────────────────┐
│  Question Editor                                        │
│  ┌───────────────────────────────────────────────────┐  │
│  │ Subject: [ Mathematics ▾ ]                       │  │
│  │ Topic:    [ Algebra ▾ ]                          │  │
│  │ Difficulty: [ Medium ● ○ ○ ]                     │  │
│  │ Source:   [ JAMB ● ○ ○ ]                         │  │
│  └───────────────────────────────────────────────────┘  │
│                                                         │
│  ┌───────────────────────────────────────────────────┐  │
│  │ Question Text                                     │  │
│  │ [_______________________________________________] │  │
│  │ [_______________________________________________] │  │
│  │ [_______________________________________________] │  │
│  └───────────────────────────────────────────────────┘  │
│                                                         │
│  ┌───────────────────────────────────────────────────┐  │
│  │ Options                                          │  │
│  │ A: [________________________]                    │  │
│  │ B: [________________________]  (Correct ✓)       │  │
│  │ C: [________________________]                    │  │
│  │ D: [________________________]                    │  │
│  └───────────────────────────────────────────────────┘  │
│                                                         │
│  ┌───────────────────────────────────────────────────┐  │
│  │ Explanation                                      │  │
│  │ [_______________________________________________] │  │
│  │ [_______________________________________________] │  │
│  └───────────────────────────────────────────────────┘  │
│                                                         │
│  [ Save Draft ]  [ Send for Review ]  [ Publish ]      │
│  [ Cancel ]                                               │
└─────────────────────────────────────────────────────────┘
```

---

## Publish Workflow UI

```
┌─────────────────────────────────────────────────────────────┐
│  Publish Workflow Board                                     │
│                                                             │
│  ┌──────────┐  ┌────────────┐  ┌─────────────┐  ┌──────┐ │
│  │  Draft   │→ │  Under     │→ │   Approved  │→ │Published│
│  │  142 qns │  │  Review    │  │   128 qns   │  │ 120 qns│ │
│  │  14% rej │  │  14 qns    │  │  8 qns      │  │  0 qns │ │
│  └──────────┘  └────────────┘  └─────────────┘  └──────┘ │
│                                                             │
│  ┌──────────┐                                              │
│  │ Rejected │   ← 4 qns (reason: duplicate content)       │
│  │   4 qns  │                                              │
│  └──────────┘                                              │
│                                                             │
│  [Filter by Subject] [Filter by Status] [Bulk Actions]     │
└─────────────────────────────────────────────────────────────┘
```

---

## Admin API Endpoints (Proxy Routes)

| Route                                    | Method  | NestJS Endpoint                                   | Purpose                         |
| ---------------------------------------- | ------- | ------------------------------------------------- | ------------------------------- |
| `/api/admin/questions`                   | GET     | `GET /api/v1/admin/questions`                     | List all questions (filterable) |
| `/api/admin/questions`                   | POST    | `POST /api/v1/admin/questions/bulk`               | Bulk CSV upload                 |
| `/api/admin/questions/:id`               | PUT     | `PATCH /api/v1/admin/questions/:id`               | Update single question          |
| `/api/admin/questions/:id`               | DELETE  | `DELETE /api/v1/admin/questions/:id`              | Deactivate question             |
| `/api/admin/questions/:id/status`        | PATCH   | `PATCH /api/v1/admin/questions/:id/status`        | Change publish status           |
| `/api/admin/questions/batch/:id/publish` | POST    | `PATCH /api/v1/admin/questions/batch/:id/publish` | Bulk publish                    |
| `/api/admin/users`                       | GET     | `GET /api/v1/admin/users`                         | List users with metrics         |
| `/api/admin/analytics`                   | GET     | `GET /api/v1/admin/analytics`                     | System-wide analytics           |
| `/api/admin/settings`                    | GET/PUT | `GET/PUT /api/v1/admin/settings`                  | System configuration            |
| `/api/admin/export/users`                | GET     | `GET /api/v1/admin/export/users`                  | Export user data (CSV)          |
| `/api/admin/export/questions`            | GET     | `GET /api/v1/admin/export/questions`              | Export question bank (CSV)      |

---

## Responsive Design Considerations

The admin dashboard is optimized for desktop use (admin work is primarily done on laptops/desktops). Key breakpoints:

| Breakpoint | Layout                                       |
| ---------- | -------------------------------------------- |
| ≥ 1024px   | Full sidebar + content + stats cards in grid |
| 768–1023px | Collapsible sidebar, 2-column stats          |
| < 768px    | Hamburger menu, single-column layout         |

---

## Admin Dashboard Deployment (AWS)

```
┌─────────────────────── AWS Infrastructure ───────────────────────┐
│                                                                  │
│  Route 53 ──▶ CloudFront ──┬──▶ S3 (static Next.js build)      │
│                              ├──▶ ECS Fargate (Next.js server   │
│                              │      for SSR pages)              │
│                              │      ──▶ NestJS Backend          │
│                              └──▶ S3 (uploaded question PDFs)  │
│                                                                  │
│  Secrets: AWS Secrets Manager                                     │
│  Logs: CloudWatch + S3 archive                                    │
│  SSL: ACM (free certificates)                                     │
│  WAF: Enabled on CloudFront distribution                          │
│  DDoS: AWS Shield (standard)                                      │
└──────────────────────────────────────────────────────────────────┘
```
