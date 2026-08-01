# NPBS Mobile API Contract

**Version:** 1.0.0
**Base URL:** `http://165.22.214.182/`
**API Prefix:** `/api`
**Last Updated:** 2026-07-31
**Maintained By:** Backend Engineering (Ecomentic)
**Shared With:** Flutter Mobile Team

---

## Overview

This document is the **single source of truth** for the NPBS mobile API. It covers every active endpoint, the two layers of authentication required, request/response shapes, business rules, and error handling.

The Flutter app is the **only consumer** of this API. The web admin panel (`/admin/*`) uses separate Filament-based routes and is not covered here.

---

## 1. Two-Layer Authentication Model

Every request to this backend must pass **two independent auth checks** in sequence.

```
Flutter App
    │
    ├─ Layer 1: HTTP Basic Auth (Nginx gate)
    │    Username: internal
    │    Password: [shared secret — see your tech lead]
    │    Header:   Authorization: Basic <base64(user:pass)>
    │    If missing/wrong → 401 from Nginx (no Laravel response)
    │
    └─ Layer 2: Sanctum Bearer Token (Laravel gate)
         Header: Authorization: Bearer <token>
         Required on: all routes except /auth/request-otp and /auth/verify-otp
         If missing/wrong → 401 from Laravel
```

> **IMPORTANT:** Both headers must be sent simultaneously on authenticated routes.
> Laravel's `Bearer` token replaces the Basic Auth `Authorization` header — you cannot send both in the same header.
> **Solution:** Put Basic Auth in a custom header or use Dio's auth options with a separate interceptor.
> **Recommended approach:** Use `Proxy-Authorization` for Basic Auth OR configure Dio to set Basic Auth first and override with Bearer for Sanctum.

### Correct Dio Setup

```dart
// Interceptor 1 — Global Basic Auth (every request)
// Interceptor 2 — Sanctum Bearer Token (authenticated requests only)
// They must NOT conflict on the Authorization header.

// Option A: Use Proxy-Authorization for Basic Auth (simplest)
options.headers['Proxy-Authorization'] = 'Basic $base64Creds';
options.headers['Authorization'] = 'Bearer $sanctumToken';

// Option B: Override order — set Basic first, then Sanctum replaces it
// (only works if the Nginx config accepts Proxy-Authorization for basic auth,
//  which requires a custom Nginx patch — not recommended)

// RECOMMENDED: Option A. Tell the backend team if you need a different approach.
```

> **Note for backend:** If `Proxy-Authorization` approach is used, the Nginx `auth_basic` config must be updated to check `$http_proxy_authorization`. This needs to be confirmed before Flutter finalises the interceptor.

---

## 2. Standard Response Envelope

All responses are JSON. HTTP status codes carry semantic meaning.

### Success
```json
{
  "message": "Human readable message (optional)",
  "<resource_key>": { ... }
}
```

### Validation Error (422)
```json
{
  "message": "The given data was invalid.",
  "errors": {
    "field_name": ["Validation error message."]
  }
}
```

### Other Errors (401, 403, 404, 500)
```json
{
  "message": "Human readable error description."
}
```

---

## 3. Common Headers

| Header | Value | Required On |
|--------|-------|-------------|
| `Authorization` | `Basic <base64(user:pass)>` | ALL requests (Nginx layer) |
| `Authorization` | `Bearer <sanctum_token>` | Authenticated requests |
| `Content-Type` | `application/json` | POST/PATCH with JSON body |
| `Content-Type` | `multipart/form-data` | File uploads |
| `Accept` | `application/json` | ALL requests (ensures JSON error responses) |

---

## 4. Endpoint Reference

### 4.1 Authentication

---

#### POST `/api/auth/request-otp`

Request an OTP for a registered mobile number.

**Auth required:** Basic Auth only (no Sanctum token)
**Allowed roles:** Any (validates internally that the user is Driver or Conductor)

**Request Body** (`application/json`)
```json
{
  "mobile_number": "9876543210"
}
```

| Field | Type | Rules |
|-------|------|-------|
| `mobile_number` | string | Required. Exactly 10 digits. |

**Success Response — 200 OK**
```json
{
  "message": "OTP sent successfully."
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 404 | Mobile number not found, or user is not a Driver/Conductor |
| 422 | Validation failed (e.g. not 10 digits) |

> **⚠️ Dev Note:** OTP is currently hardcoded to `123456`. This will be replaced with a real SMS gateway before production go-live.

---

#### POST `/api/auth/verify-otp`

Verify the OTP and receive a Sanctum access token.

**Auth required:** Basic Auth only
**Allowed roles:** Driver, Conductor

**Request Body** (`application/json`)
```json
{
  "mobile_number": "9876543210",
  "otp": "123456"
}
```

| Field | Type | Rules |
|-------|------|-------|
| `mobile_number` | string | Required. Exactly 10 digits. |
| `otp` | string | Required. Exactly 6 digits. |

**Success Response — 200 OK**
```json
{
  "message": "Login successful.",
  "access_token": "1|abc123...",
  "user": {
    "id": 5,
    "name": "Ramesh Kumar",
    "email": "ramesh@example.com",
    "mobile_number": "9876543210",
    "role_id": 3,
    "role": {
      "id": 3,
      "name": "Driver"
    }
  }
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 401 | OTP is invalid or has expired (OTPs expire after 10 minutes) |
| 422 | Validation failed |

> Store `access_token` securely (e.g., Flutter `flutter_secure_storage`). Use it as `Bearer <token>` on all subsequent requests.

---

#### POST `/api/auth/logout`

Revoke the current Sanctum token.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Request Body:** None

**Success Response — 200 OK**
```json
{
  "message": "Logged out successfully."
}
```

---

### 4.2 Profile

---

#### GET `/api/profile`

Fetch the authenticated user's profile.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Response — 200 OK**
```json
{
  "user": {
    "id": 5,
    "name": "Ramesh Kumar",
    "email": "ramesh@example.com",
    "mobile_number": "9876543210",
    "role_id": 3,
    "role": {
      "id": 3,
      "name": "Driver"
    }
  }
}
```

---

### 4.3 Assignments (Duty Schedule)

---

#### GET `/api/assignments`

Fetch the authenticated user's upcoming assignments (today and future).

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Query Parameters:** None

**Filtering behaviour (automatic — based on role):**
- Driver → only assignments where they are the driver
- Conductor → only assignments where they are the conductor

**Response — 200 OK**
```json
{
  "assignments": [
    {
      "id": 12,
      "date": "2026-06-29",
      "status": "active",
      "bus": {
        "id": 3,
        "registration_number": "UP32AB1234",
        "bus_number": "BUS-03",
        "vehicle_type": "Non-AC"
      },
      "route": {
        "id": 2,
        "name": "Lucknow - Kanpur Express",
        "start_location": "Lucknow",
        "end_location": "Kanpur",
        "total_km": "80.50",
        "stops": [
          {
            "id": 5,
            "stop_name": "Unnao",
            "distance_from_start": 40,
            "sequence_order": 1
          }
        ]
      },
      "driver": {
        "id": 5,
        "name": "Ramesh Kumar"
      },
      "conductor": {
        "id": 7,
        "name": "Suresh Singh"
      }
    }
  ]
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 401 | Invalid/missing token |

---

### 4.4 Finance — Expense Submission

---

#### POST `/api/finance/expense`

Submit a trip expense (fuel, toll, etc.).

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor (must be assigned to the given `assignment_id`)

**Request Body** (`application/json` or `multipart/form-data` if attaching receipt)
```json
{
  "assignment_id": 12,
  "expense_type_id": 3,
  "amount": 500.00,
  "description": "Diesel refill at Unnao pump"
}
```

| Field | Type | Rules |
|-------|------|-------|
| `assignment_id` | integer | Required. Must exist in `assignments` table. |
| `expense_type_id` | integer | Required. Must exist in `expense_types` table. Get valid IDs from `/api/expense-types`. |
| `amount` | numeric | Required. Min: 0. |
| `description` | string | Optional. Free text. |
| `receipt` | file | Optional. JPG/JPEG/PNG only. Max 5 MB. |

**Success Response — 200 OK**
```json
{
  "message": "Expense submitted successfully.",
  "expense": {
    "id": 45,
    "assignment_id": 12,
    "expense_type_id": 3,
    "amount": "500.00",
    "description": "Diesel refill at Unnao pump",
    "created_at": "2026-06-29T10:30:00.000000Z"
  }
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 403 | User is not assigned to the given assignment |
| 404 | Assignment not found |
| 422 | Validation failed |

---

#### POST `/api/finance/cash`

Submit cash collected for a trip. **Conductor only.**

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Conductor only

**Request Body** (`application/json`)
```json
{
  "assignment_id": 12,
  "amount": 4250.00,
  "denominations": {
    "500": 8,
    "100": 2,
    "50": 1
  }
}
```

| Field | Type | Rules |
|-------|------|-------|
| `assignment_id` | integer | Required. Must exist. Conductor must be assigned. |
| `amount` | numeric | Required. Min: 0. Total cash collected. |
| `denominations` | object | Optional. Key = denomination value, Value = count. |

**Success Response — 200 OK**
```json
{
  "message": "Cash collection submitted successfully.",
  "cash_collection": {
    "id": 18,
    "assignment_id": 12,
    "conductor_id": 7,
    "amount": "4250.00",
    "denominations": { "500": 8, "100": 2, "50": 1 },
    "created_at": "2026-06-29T18:00:00.000000Z"
  }
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 403 | User is not a Conductor, or not assigned to the given assignment |
| 404 | Assignment not found |
| 422 | Validation failed |

---

### 4.5 Leaves

---

#### GET `/api/leaves`

List all leave requests for the authenticated user.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Response — 200 OK**
```json
{
  "leaves": [
    {
      "id": 8,
      "start_date": "2026-07-10",
      "end_date": "2026-07-12",
      "reason": "Family function",
      "status": "pending",
      "is_emergency": false,
      "document_path": null,
      "created_at": "2026-06-28T14:00:00.000000Z"
    }
  ]
}
```

`status` values: `pending` | `approved` | `rejected`

---

#### POST `/api/leaves`

Submit a new leave request.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Request Body** (`multipart/form-data` if attaching document, otherwise `application/json`)

```json
{
  "start_date": "2026-07-10",
  "end_date": "2026-07-12",
  "reason": "Family function",
  "is_emergency": false
}
```

| Field | Type | Rules |
|-------|------|-------|
| `start_date` | date (YYYY-MM-DD) | Required. Must be today or future. |
| `end_date` | date (YYYY-MM-DD) | Required. Must be ≥ start_date. |
| `reason` | string | Required. |
| `is_emergency` | boolean | Optional. Defaults to false. |
| `document` | file | Optional. JPG/JPEG/PNG/PDF. Max 5 MB. |

**Business Rules (enforced server-side):**
- Minimum 10 days advance notice required (unless `is_emergency: true`)
- Maximum 2 approved leaves per 6-month period

**Success Response — 200 OK**
```json
{
  "message": "Leave application submitted successfully.",
  "leave": {
    "id": 9,
    "user_id": 5,
    "start_date": "2026-07-10",
    "end_date": "2026-07-12",
    "status": "pending",
    "reason": "Family function",
    "is_emergency": false,
    "document_path": null,
    "created_at": "2026-06-29T09:00:00.000000Z"
  }
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 422 | Validation failed OR business rule violated (message explains which rule) |

---

### 4.6 Device Tokens (Push Notifications)

---

#### POST `/api/device-tokens`

Register or update the FCM token for push notifications. Call this after login.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Request Body** (`application/json`)
```json
{
  "fcm_token": "eXz9bT...",
  "platform": "android"
}
```

| Field | Type | Rules |
|-------|------|-------|
| `fcm_token` | string | Required. FCM registration token from Firebase. |
| `platform` | string | Required. Max 20 chars. Use `"android"`. |

**Success Response — 201 Created**
```json
{
  "message": "Device token registered successfully.",
  "token": {
    "id": 11,
    "user_id": 5,
    "platform": "android",
    "fcm_token": "eXz9bT...",
    "last_active_at": "2026-06-29T09:05:00.000000Z"
  }
}
```

---

#### DELETE `/api/device-tokens`

Remove the FCM token for this user's Android device. Call this on logout.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Request Body:** None

**Success Response — 200 OK**
```json
{
  "message": "Device token removed."
}
```

---

### 4.7 Notifications

---

#### GET `/api/notifications`

Fetch the user's notification feed. Paginated (20 per page).

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Response — 200 OK**
```json
{
  "notifications": {
    "data": [
      {
        "id": 3,
        "title": "Route Diversion Alert",
        "body": "Your route has been modified due to road closure at Unnao.",
        "read_at": null,
        "created_at": "2026-06-28T16:00:00.000000Z"
      }
    ],
    "current_page": 1,
    "last_page": 1,
    "per_page": 20,
    "total": 1
  }
}
```

`read_at`: `null` if unread, ISO timestamp if read.

---

#### PATCH `/api/notifications/{id}/read`

Mark a notification as read.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**URL Parameter:** `id` — notification ID

**Request Body:** None

**Success Response — 200 OK**
```json
{
  "message": "Notification marked as read."
}
```

**Error Responses**
| Status | Condition |
|--------|-----------|
| 404 | Notification not found or does not belong to user |

---

### 4.8 Reference Data

---

#### GET `/api/expense-types`

Fetch the list of valid expense type options for the expense submission form.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Response — 200 OK**
```json
{
  "expense_types": [
    { "id": 1, "name": "Diesel" },
    { "id": 2, "name": "Toll" },
    { "id": 3, "name": "Maintenance" }
  ]
}
```

---

#### GET `/api/daily-cash-reports`

Fetch daily cash reports for assignments the user was part of.

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Driver, Conductor

**Query Parameters (optional)**

| Param | Type | Description |
|-------|------|-------------|
| `assignment_id` | integer | Filter to a specific assignment |

**Response — 200 OK**
```json
{
  "daily_cash_reports": [
    {
      "id": 4,
      "assignment_id": 12,
      "total_collection": "4250.00",
      "total_expense": "500.00",
      "net_cash_deposited": "3750.00",
      "created_at": "2026-06-29T20:00:00.000000Z"
    }
  ]
}
```

---

#### GET `/api/ticket-issuances`

Fetch ticket books issued to the authenticated conductor. **Conductor only.**

**Auth required:** Basic Auth + Bearer Token
**Allowed roles:** Conductor only

**Query Parameters (optional)**

| Param | Type | Description |
|-------|------|-------------|
| `assignment_id` | integer | Filter to a specific assignment |

**Response — 200 OK**
```json
{
  "ticket_issuances": [
    {
      "id": 2,
      "conductor_id": 7,
      "assignment_id": 12,
      "issued_at": "2026-06-29T06:00:00.000000Z",
      "ticket_book": {
        "id": 1,
        "book_number": "TB-001",
        "start_serial": 1,
        "end_serial": 100
      }
    }
  ]
}
```

---

## 5. Complete Route Map

| Method | Endpoint | Auth | Roles |
|--------|----------|------|-------|
| POST | `/api/auth/request-otp` | Basic only | Driver, Conductor |
| POST | `/api/auth/verify-otp` | Basic only | Driver, Conductor |
| POST | `/api/auth/logout` | Basic + Bearer | Driver, Conductor |
| GET | `/api/profile` | Basic + Bearer | Driver, Conductor |
| GET | `/api/assignments` | Basic + Bearer | Driver, Conductor |
| POST | `/api/finance/expense` | Basic + Bearer | Driver, Conductor |
| GET | `/api/expense-types` | Basic + Bearer | Driver, Conductor |
| GET | `/api/leaves` | Basic + Bearer | Driver, Conductor |
| POST | `/api/leaves` | Basic + Bearer | Driver, Conductor |
| POST | `/api/device-tokens` | Basic + Bearer | Driver, Conductor |
| DELETE | `/api/device-tokens` | Basic + Bearer | Driver, Conductor |
| GET | `/api/notifications` | Basic + Bearer | Driver, Conductor |
| PATCH | `/api/notifications/{id}/read` | Basic + Bearer | Driver, Conductor |
| POST | `/api/finance/cash` | Basic + Bearer | **Conductor only** |
| GET | `/api/daily-cash-reports` | Basic + Bearer | Driver, Conductor |
| GET | `/api/ticket-issuances` | Basic + Bearer | **Conductor only** |

---

## 6. Error Code Reference

| HTTP Status | Meaning |
|-------------|---------|
| 200 | Success |
| 201 | Resource created |
| 401 | Unauthenticated (wrong/missing token or Basic Auth) |
| 403 | Authenticated but not authorised (wrong role or wrong assignment) |
| 404 | Resource not found |
| 422 | Validation failed or business rule violated |
| 500 | Server error — report to backend team |

---

## 7. Known Limitations / Pre-Go-Live Items

| # | Item | Impact |
|---|------|--------|
| 1 | OTP is hardcoded to `123456` | Real SMS gateway not yet integrated — **pre-launch blocker** |
| 2 | Global Basic Auth not yet active on Nginx | Config is ready on backend; needs to be activated before Flutter ships |
| 3 | FCM push notifications require Firebase project setup | Backend is ready to send; Flutter needs `google-services.json` |
| 4 | Sanctum token expiry policy | Not yet set in `.env` — tokens currently do not expire |

---

## 8. Versioning

This contract is **v1.0.0** and maps to the current state of the `main` branch of the backend repository.

Any breaking changes to this API will be versioned (e.g., `/api/v2/...`) and communicated in advance. Non-breaking additions (new optional fields, new endpoints) will be noted in the changelog section below.

### Changelog

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2026-06-28 | Initial contract. All 16 endpoints documented. |

---

## 9. Contact

Backend questions → Backend Engineering Lead (Ecomentic)
API access credentials → Shared via secure channel (not this document)
