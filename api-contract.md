# NPBS Mobile API Contract — Single Source of Truth

**Specification Version:** 2.2.0  
**Target Environment:** Production (`http://165.22.214.182/`) / Local Sail (`http://localhost:8081/`)  
**API Prefix:** `/api`  
**Last Updated:** 2026-10-19  
**Audience:** Flutter Mobile Engineering & Backend API Integration  
**Backend Framework:** Laravel 13 (PHP 8.5) & PostgreSQL 16  

---

## Table of Contents

1. [Architectural Overview & Global Standards](#1-architectural-overview--global-standards)
2. [Authentication & Session Lifecycle](#2-authentication--session-lifecycle)
3. [Global Response Envelopes & Error Conventions](#3-global-response-envelopes--error-conventions)
4. [Complete API Endpoints Directory](#4-complete-api-endpoints-directory)
   - [4.1 POST /api/auth/request-otp](#41-post-apiauthrequest-otp)
   - [4.2 POST /api/auth/verify-otp](#42-post-apiauthverify-otp)
   - [4.3 POST /api/auth/logout](#43-post-apiauthlogout)
   - [4.4 GET /api/capabilities](#44-get-apicapabilities)
   - [4.5 GET /api/profile](#45-get-apiprofile)
   - [4.5.1 PUT /api/profile](#451-put-apiprofile)
   - [4.5.2 GET /api/profile/documents](#452-get-apiprofiledocuments)
   - [4.5.3 POST /api/profile/documents](#453-post-apiprofiledocuments)
   - [4.5.4 GET /api/profile/documents/{id}/file](#454-get-apiprofiledocumentsidfile)
   - [4.5.5 DELETE /api/profile/documents/{id}](#455-delete-apiprofiledocumentsid)
   - [4.6 GET /api/assignments](#46-get-apiassignments)
   - [4.7 GET /api/expense-types](#47-get-apiexpense-types)
   - [4.8 POST /api/finance/expense](#48-post-apifinanceexpense)
   - [4.8.1 PUT /api/finance/expense/{id}](#481-put-apifinanceexpenseid)
   - [4.9 POST /api/finance/cash](#49-post-apifinancecash)
   - [4.9.1 PUT /api/finance/cash/{id}](#491-put-apifinancecashid)
   - [4.10 GET /api/daily-cash-reports](#410-get-apidaily-cash-reports)
   - [4.11 GET /api/ticket-issuances](#411-get-apiticket-issuances)
   - [4.12 GET /api/leaves](#412-get-apileaves)
   - [4.13 POST /api/leaves](#413-post-apileaves)
   - [4.14 POST /api/device-tokens](#414-post-apidevice-tokens)
   - [4.15 DELETE /api/device-tokens](#415-delete-apidevice-tokens)
   - [4.16 GET /api/notifications](#416-get-apinotifications)
   - [4.17 GET /api/notifications/unread-count](#417-get-apinotificationsunread-count)
   - [4.18 PATCH /api/notifications/{id}/read](#418-patch-apinotificationsidread)
   - [4.19 POST /api/notifications/mark-all-read](#419-post-apinotificationsmark-all-read)
   - [4.20 GET /api/settings](#420-get-apisettings)
   - [4.21 GET /maintenance-preview](#421-get-maintenance-preview)
5. [Master Error Code Matrix](#5-master-error-code-matrix)
6. [Summary Route Matrix](#6-summary-route-matrix)

---


## 1. Architectural Overview & Global Standards

### 1.1 Zero-Parameter Identity Resolution
The mobile app **never passes user IDs, driver IDs, or conductor IDs** in URL parameters or query strings for data retrieval (e.g., `GET /api/assignments`, `GET /api/leaves`, `GET /api/ticket-issuances`, `GET /api/notifications`).
- The backend automatically extracts `$request->user()` from the decrypted Sanctum Bearer token.
- Role-based scopes (e.g., `driver_id = user.id` vs `conductor_id = user.id`) and date restrictions (`date >= today`) are applied server-side.
- This strictly eliminates Insecure Direct Object Reference (IDOR) vulnerabilities.

### 1.2 Monetary Precision Standard (Paise vs INR)
- **Database Layer**: All monetary figures are stored as integer paise ($1\text{ INR} = 100\text{ paise}$) using PostgreSQL `bigint` columns.
- **Request Payloads**: Mobile sends standard decimal INR values (e.g., `500.00` or `500`). The backend converts them via `MoneyService::inrToPaise()`.
- **Response Payloads**: The backend returns integer paise (e.g., `50000`) or dual fields. Mobile apps should divide integer paise by 100 for display formatting.

### 1.3 Mandatory Headers on All Requests

```http
Authorization: Bearer <sanctum_token>
Accept: application/json
Content-Type: application/json (or multipart/form-data for file uploads)
```

> [!IMPORTANT]
> Always send `Accept: application/json`. Without this header, Laravel will return HTML redirects on validation failures instead of standard JSON 422 payloads.

---

## 2. Authentication & Session Lifecycle

```
[ Mobile App ] ─── 1. POST /api/auth/request-otp ──────────► [ Backend (Rate limited 5/min) ]
               ◄─── 2. 6-Digit OTP Sent (5-Day Expiry) ──────
               ─── 3. POST /api/auth/verify-otp ───────────► [ Backend validates DB / Cache ]
               ◄─── 4. Returns Sanctum Bearer Token ────────
               ─── 5. Authenticated Requests (Bearer) ─────► [ Automatic User / Role Scopes ]
```

> [!NOTE]
> **Mobile Sanctum Isolation vs. Web Admin 2FA:**  
> The web administrative portal enforces mandatory Email 2-Factor Authentication (OTP via Brevo) for Admin & Super Admin logins. However, the mobile crew endpoints (`/api/auth/request-otp` and `/api/auth/verify-otp`) are **strictly isolated** from this web policy. Drivers and conductors authenticate purely via mobile OTP, ensuring zero disruption or added friction for on-the-road crew members.

---


## 3. Global Response Envelopes & Error Conventions

### 3.1 Standard Success Envelope
```json
{
  "message": "Human readable success message (optional)",
  "<resource_key>": { ... }
}
```

### 3.2 Standard Field Validation Failure (`422 Unprocessable Content`)
Occurs when request parameters violate validation constraints (e.g., missing required field, non-numeric amount, invalid file format):
```json
{
  "message": "The given data was invalid.",
  "errors": {
    "field_name": [
      "The field_name is required.",
      "The selected field_name is invalid."
    ]
  }
}
```

### 3.3 Domain Business Rule Failure (`422 Unprocessable Content`)
Occurs when form parameters pass format checks but violate a domain business invariant (e.g., applying for leave with $< 10$ days notice without emergency flag):
```json
{
  "message": "Leave application must be submitted at least 10 days prior."
}
```

### 3.4 Authorization & Authentication Errors (`401` / `403`)
```json
// 401 Unauthenticated
{
  "message": "Unauthenticated."
}

// 403 Forbidden / Assignment Mismatch
{
  "success": false,
  "message": "Unauthorized for this assignment."
}
```

---

## 4. Complete API Endpoints Directory

---

### 4.1 POST `/api/auth/request-otp`

Request a one-time password (OTP) for mobile number login.

- **Authentication:** None (Public)
- **Rate Limit:** 5 requests / minute (`throttle:5,1`)
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Accept` | `application/json` | Yes |
| `Content-Type` | `application/json` | Yes |

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `mobile_number` | string | **Required** | Must match regex `/^\+?[0-9]{10,15}$/`. Supports international format (e.g., `+919876543210`) or plain 10-digit format (`9876543210`). |

#### Request Payload Example
```json
{
  "mobile_number": "+919876543210"
}
```

#### Under the Hood Mechanics
1. Sanitizes `mobile_number` by stripping non-digit characters and matches by full string or last 10 digits (`LIKE %<last10>`).
2. Checks user role: User **must** have `role: Driver` or `role: Conductor`. Admin accounts cannot use mobile OTP endpoints.
3. Generates a cryptographically secure 6-digit numeric OTP and stores it in the database (`latest_otp`, `otp_expires_at = now()->addDays(5)`) and Redis cache with a **5-day expiration window**. The latest issued OTP is also prominently visible to fleet administrators in the Filament Admin tables for rapid workforce dispatch.

#### Success Response (`200 OK`)
```json
{
  "message": "OTP sent successfully."
}
```

#### Error Responses & 422 Triggers
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `404` | Phone number not found or user is not a Driver/Conductor | `{"message": "User not found or not authorized for mobile app."}` |
| `422` | Missing `mobile_number` | `{"message": "The mobile number field is required.", "errors": {"mobile_number": ["The mobile number field is required."]}}` |
| `422` | Invalid phone regex format | `{"message": "The mobile number field format is invalid.", "errors": {"mobile_number": ["The mobile number field format is invalid."]}}` |
| `429` | Exceeded 5 requests in 60 seconds | `{"message": "Too Many Attempts."}` |

#### Flutter / Dart Dio Code Example
```dart
final response = await dio.post(
  '/api/auth/request-otp',
  data: {'mobile_number': '+919876543210'},
  options: Options(headers: {'Accept': 'application/json'}),
);
```

---

### 4.2 POST `/api/auth/verify-otp`

Verify the OTP code and obtain the personal access token.

- **Authentication:** None (Public)
- **Rate Limit:** 5 requests / minute (`throttle:5,1`)
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Accept` | `application/json` | Yes |
| `Content-Type` | `application/json` | Yes |

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `mobile_number` | string | **Required** | Must match regex `/^\+?[0-9]{10,15}$/`. Same number used in `request-otp`. |
| `otp` | string | **Required** | Exactly 6 numeric digits (e.g. `"481920"`). Valid for 5 days. |

#### Request Payload Example
```json
{
  "mobile_number": "+919876543210",
  "otp": "481920"
}
```

#### Under the Hood Mechanics
1. Looks up the user by `mobile_number` (10-digit fallback).
2. Validates against `$user->latest_otp` where `otp_expires_at` is in the future (within 5 days), with fallback to Redis cache (`otp_<mobile>`). If missing, expired, or mismatched $\to$ returns `401 Unauthorized`.
3. Issues a Laravel Sanctum Bearer token scoped to the user's role: `$user->createToken(..., [$roleName])`.
4. Records the login event in `activity_logs`. The `latest_otp` remains accessible on the user model for administrative auditing.

#### Success Response (`200 OK`)
```json
{
  "message": "Login successful.",
  "access_token": "1|qXyZ890abcdef1234567890...",
  "user": {
    "id": 5,
    "name": "Ramesh Kumar",
    "emp_id": "DRV-001",
    "mobile_number": "+919876543210",
    "status": "active",
    "role": {
      "id": 3,
      "name": "Driver"
    }
  }
}
```

#### Error Responses & 422 Triggers
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `401` | Invalid or expired OTP | `{"message": "Invalid or expired OTP."}` |
| `404` | Mobile number not found | `{"message": "User not found or not authorized for mobile app."}` |
| `422` | Missing `otp` field | `{"message": "The otp field is required.", "errors": {"otp": ["The otp field is required."]}}` |
| `422` | OTP length not 6 characters | `{"message": "The otp field must be 6 characters.", "errors": {"otp": ["The otp field must be 6 characters."]}}` |

#### Flutter / Dart Dio Code Example
```dart
final response = await dio.post(
  '/api/auth/verify-otp',
  data: {
    'mobile_number': '+919876543210',
    'otp': '481920',
  },
  options: Options(headers: {'Accept': 'application/json'}),
);
final token = response.data['access_token'];
```

---

### 4.3 POST `/api/auth/logout`

Revoke the current Sanctum Bearer token and terminate session.

- **Authentication:** Bearer Token
- **Allowed Roles:** Any authenticated mobile user

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Under the Hood Mechanics
1. Deletes the active access token from `personal_access_tokens` table via `$user->currentAccessToken()->delete()`.
2. Logs a `logout` activity audit record.

#### Success Response (`200 OK`)
```json
{
  "message": "Logged out successfully."
}
```

#### Error Responses
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `401` | Missing or invalid Bearer token | `{"message": "Unauthenticated."}` |

---

### 4.4 GET `/api/capabilities`

Retrieve system operational mode and enabled mobile modules.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Under the Hood Mechanics
Inspects server fleet mode via `FleetMode::mode()`. When operating in Bus mode, sets `cash_collections`, `ticket_books`, and `daily_cash_reports` to `true`.

#### Success Response (`200 OK`)
```json
{
  "fleet_mode": "bus",
  "features": {
    "cash_collections": true,
    "ticket_books": true,
    "daily_cash_reports": true,
    "consignments": false,
    "eway_bill": false,
    "proof_of_delivery": false,
    "trip_advances": false,
    "helpers": false,
    "co_drivers": false,
    "leave_requests": true,
    "expenses": true
  }
}
```

---

### 4.5 GET `/api/profile`

Retrieve user profile details for account view and sidebar.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Under the Hood Mechanics
1. Fetches authenticated user with eager-loaded `role`.
2. **Role-Aware Field Exposure**:
   - For **Driver**: Exposes `license_number` (decrypted), `license_expiry_date`, `aadhaar_number` (decrypted), `emergency_contact`, `mobile_number`, and `mobile_number_2`.
   - For **Conductor**: Exposes `aadhaar_number` (decrypted), `emergency_contact`, `mobile_number`, and `mobile_number_2`, while omitting `license_number` and `license_expiry_date`.
3. Generates complete public storage URL for `profile_photo_url`.

#### Success Response — Driver (`200 OK`)
```json
{
  "user": {
    "id": 5,
    "name": "Ramesh Kumar",
    "emp_id": "DRV-001",
    "mobile_number": "+919876543210",
    "mobile_number_2": "+919876543211",
    "license_number": "DL-HP-2020-001",
    "license_expiry_date": "2028-06-30T00:00:00.000000Z",
    "aadhaar_number": "123456789012",
    "emergency_contact": "+919876543999",
    "address": "VPO Sanjay, Distt Shimla, HP",
    "joining_date": "2025-05-16T00:00:00.000000Z",
    "status": "active",
    "role": {
      "id": 3,
      "name": "Driver"
    },
    "profile_photo_url": "http://165.22.214.182/storage/profile-photos/user5.jpg"
  }
}
```

#### Success Response — Conductor (`200 OK`)
```json
{
  "user": {
    "id": 6,
    "name": "Suresh Verma",
    "emp_id": "CON-001",
    "mobile_number": "+919816002001",
    "mobile_number_2": null,
    "aadhaar_number": "987654321098",
    "emergency_contact": "+919816002999",
    "address": "VPO Kangra, Distt Kangra, HP",
    "joining_date": "2025-05-20T00:00:00.000000Z",
    "status": "active",
    "role": {
      "id": 4,
      "name": "Conductor"
    },
    "profile_photo_url": null
  }
}
```

---

### 4.5.1 PUT/PATCH `/api/profile`

Update editable profile fields. Drivers can update their commercial driving license number, license expiry date, and secondary mobile number. Conductors can update their secondary mobile number only.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |
| `Content-Type` | `application/json` | Yes |

#### Request Parameters Table
| Field | Type | Driver | Conductor | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- | :--- |
| `mobile_number_2` | string | Optional | Optional | Max 20 characters (e.g. `"+919816001002"`). |
| `license_number` | string | Optional | 🚫 Prohibited | Commercial driving license string (max 50 chars). Returns 422 if sent by Conductor. |
| `license_expiry_date` | string | Optional | 🚫 Prohibited | Format `YYYY-MM-DD` (e.g. `"2029-12-31"`). Returns 422 if sent by Conductor. |
| `license_document` | file (binary) | Optional | 🚫 Prohibited | Physical driving license scan (PDF, PNG, JPG, WEBP, max 10MB). Stored privately. Returns 422 if sent by Conductor. |
| `aadhaar_document` | file (binary) | Optional | Optional | Physical Aadhaar card scan (PDF, PNG, JPG, WEBP, max 10MB). Stored privately. |

> [!IMPORTANT]
> **Read-Only System Fields:** `name`, `emp_id`, `mobile_number` (Mobile 1), `aadhaar_number`, `role_id`, and `status` are strictly immutable via this endpoint and cannot be modified by crew members.

#### Driver Update Multipart Request Example
```dart
final formData = FormData.fromMap({
  'license_number': 'DL-HP-2020-001-RENEWED',
  'license_expiry_date': '2031-12-31',
  'mobile_number_2': '+919816099999',
  'license_document': await MultipartFile.fromFile('/path/to/dl.pdf', filename: 'dl.pdf'),
  'aadhaar_document': await MultipartFile.fromFile('/path/to/aadhaar.jpg', filename: 'aadhaar.jpg'),
});

final response = await dio.post(
  '/api/profile',
  data: formData,
  options: Options(headers: {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  }),
);
```

---

### 4.5.2 GET `/api/profile/documents`

Fetch all uploaded statutory compliance documents (e.g. Driving License, Aadhaar Card, Police Verification, Medical Certificate) for the authenticated crew member.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Success Response (`200 OK`)
```json
{
  "documents": [
    {
      "id": 1,
      "user_id": 5,
      "document_type": "Driving License",
      "document_number": "DL-HP-2020-001",
      "issue_date": "2024-01-01",
      "expiry_date": "2029-01-01",
      "is_expired": false,
      "is_expiring_soon": false,
      "mime_type": "application/pdf",
      "file_size_bytes": 524288,
      "file_url": "http://165.22.214.182/api/profile/documents/1/file",
      "notes": "Commercial heavy vehicle endorsement copy",
      "created_at": "2026-10-17T17:00:00.000000Z"
    },
    {
      "id": 2,
      "user_id": 5,
      "document_type": "Aadhaar Card",
      "document_number": "123456789012",
      "issue_date": null,
      "expiry_date": null,
      "is_expired": false,
      "is_expiring_soon": false,
      "mime_type": "image/jpeg",
      "file_size_bytes": 1048576,
      "file_url": "http://165.22.214.182/api/profile/documents/2/file",
      "notes": null,
      "created_at": "2026-10-17T17:05:00.000000Z"
    }
  ]
}
```

---

### 4.5.3 POST `/api/profile/documents`

Upload a statutory compliance document scan or PDF to private storage.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor
- **Content-Type:** `multipart/form-data`

#### Request Parameters (Multipart Form-Data)
| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `document_type` | string | **Yes** | One of: `Driving License` (Driver only), `Aadhaar Card`, `PAN Card`, `Police Verification`, `Medical Fitness Certificate`, `Driver Badge / Commercial Verification`, `Training Certificate`, `Address Proof`, `Other`. |
| `file` | file | **Yes** | PDF, PNG, JPG, JPEG, WEBP scan up to **10MB (10240 KB)**. |
| `document_number` | string | Optional | Document identifier string (e.g. `DL-HP-2020-001` or 12-digit Aadhaar). |
| `issue_date` | string | Optional | `YYYY-MM-DD` |
| `expiry_date` | string | Optional | `YYYY-MM-DD` |
| `notes` | string | Optional | Max 1000 characters remarks. |

#### Flutter / Dart Dio Code Example
```dart
final formData = FormData.fromMap({
  'document_type': 'Driving License',
  'document_number': 'DL-HP-2020-001',
  'expiry_date': '2029-01-01',
  'file': await MultipartFile.fromFile(file.path, filename: 'license.pdf'),
});

final response = await dio.post(
  '/api/profile/documents',
  data: formData,
  options: Options(headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}),
);
print(response.data['document']['file_url']);
```

#### Success Response (`201 Created`)
```json
{
  "message": "Document uploaded successfully.",
  "document": {
    "id": 1,
    "user_id": 5,
    "document_type": "Driving License",
    "document_number": "DL-HP-2020-001",
    "issue_date": null,
    "expiry_date": "2029-01-01",
    "is_expired": false,
    "is_expiring_soon": false,
    "mime_type": "application/pdf",
    "file_size_bytes": 524288,
    "file_url": "http://165.22.214.182/api/profile/documents/1/file",
    "notes": null,
    "created_at": "2026-10-17T17:00:00.000000Z"
  }
}
```

---

### 4.5.4 GET `/api/profile/documents/{id}/file`

Securely stream / download a private document file.

- **Authentication:** Bearer Token
- **Authorization Guard:** Must be the document owner (`user_id = user.id`) OR an administrator (`role = Admin | Super Admin`). Returns `403 Forbidden` otherwise.

#### Success Response (`200 OK`)
Binary file stream with appropriate `Content-Type: application/pdf`, `image/jpeg`, or `image/png` headers and `Cache-Control: private`.

---

### 4.5.5 DELETE `/api/profile/documents/{id}`

Delete an uploaded document record and permanently remove its file from private disk storage.

- **Authentication:** Bearer Token
- **Authorization Guard:** Must be the document owner OR an administrator.

#### Success Response (`200 OK`)
```json
{
  "message": "Document deleted successfully."
}
```

---

### 4.6 GET `/api/assignments`

Fetch assigned trips and route schedules for the authenticated crew member.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters (Query String — All Optional)
| Parameter | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `scope` | `all` \| `upcoming` \| `past` | `all` | Fast scope toggle. `all` = no date filter (default). `upcoming` = `date >= today`. `past` = `date < today`. (When `past`, automatically loads finance relations). |
| `with_finance` | `boolean` (`1` / `true`) | `false` | Force eager-loading of `cash_collection` and `expenses` relations regardless of scope. |
| `date` | `YYYY-MM-DD` | — | Specific day filter. Overrides `scope`. |
| `start_date` | `YYYY-MM-DD` | — | Range start (requires `end_date`). Overrides `scope`. |
| `end_date` | `YYYY-MM-DD` | — | Range end (requires `start_date`). Overrides `scope`. |
| `status` | `scheduled` \| `in_progress` \| `completed` \| `cancelled` | — | Filter by assignment status. |
| `page` | `int` | — | Enable pagination. When provided, response includes `meta` object. |
| `per_page` | `int` | `20` | Items per page (max 50). Only effective when `page` is provided. |

> **Behavior Change:** Calling `GET /api/assignments` with zero query parameters now returns **all** assignments (historical and upcoming) by default. To fetch only future assignments, explicitly pass `scope=upcoming`. When `scope=past` is requested (or `with_finance=1`), `cash_collection` and `expenses` are loaded directly on each assignment record.

#### Under the Hood Mechanics
1. Reads authenticated user role `$user->role->name`.
2. **Date Filtering Priority**: `date` param → `start_date`+`end_date` range → `scope` toggle (default `all`).
3. **Role-Based Dynamic Query Filter**:
   - If `role == 'Driver'`: Filters `where('driver_id', $user->id)->orWhere('co_driver_id', $user->id)`.
   - If `role == 'Conductor'`: Filters `where('conductor_id', $user->id)`.
   - If `role == 'Helper'`: Filters `where('helper_id', $user->id)`.
4. **Eager Loading**: Joins `schedule.scheduleStops`, `route.stops`, `route.fares`, `bus`, and conditionally `cashCollection.cashDenominations` + `expenses.expenseType` when `scope=past` or `with_finance=1`.
5. **Multi-Trip Support**: Dispatches are constrained by schedule-scoped PostgreSQL partial unique indexes (`unique_active_vehicle_schedule_assignment` and `unique_active_driver_schedule_assignment`), enabling multi-trip assignments on the same calendar day for crew and vehicles without false double-booking rejections.
6. **Ordering**: Chronologically ordered by trip date (`orderBy('date', 'asc')`).
7. **Pagination**: Only when `page` query param is provided. Returns `meta` object alongside `assignments`.

#### Success Response (`200 OK` — `scope=past` or with finance records)
```json
{
  "assignments": [
    {
      "id": 12,
      "bus": {
        "id": 3,
        "registration_number": "RJ-14-PA-1234"
      },
      "schedule": {
        "id": 10,
        "name": "Morning Express",
        "departure_time": "06:00",
        "arrival_time": "11:30"
      },
      "route": {
        "id": 2,
        "name": "Delhi to Jaipur",
        "route_fares": [
          {
            "id": 1,
            "from_stop": "Delhi ISBT",
            "to_stop": "Jaipur Sindhi Camp",
            "fare_paise": 45000,
            "fare_inr": 450.00
          }
        ],
        "stops": [
          {
            "id": 101,
            "stop_name": "Delhi ISBT",
            "stop_order": 1,
            "direction": "outbound",
            "day": 1,
            "arrival_time": "06:00",
            "departure_time": "06:15"
          },
          {
            "id": 102,
            "stop_name": "Jaipur Sindhi Camp",
            "stop_order": 2,
            "direction": "outbound",
            "day": 1,
            "arrival_time": "11:30",
            "departure_time": "11:45"
          }
        ]
      },
      "assignment_date": "2026-10-19",
      "status": "completed",
      "has_cash_submitted": true,
      "cash_collection": {
        "id": 18,
        "amount_paise": 425000,
        "amount_inr": 4250.00,
        "status": "pending",
        "denomination_mismatch": false,
        "denominations": [
          { "denomination": 500, "count": 8 },
          { "denomination": 100, "count": 2 },
          { "denomination": 50, "count": 1 }
        ],
        "notes": "Evening shift cash deposit",
        "created_at": "2026-10-19T18:00:00.000000Z",
        "updated_at": "2026-10-19T18:00:00.000000Z"
      },
      "has_expenses_submitted": true,
      "expenses": [
        {
          "id": 45,
          "expense_type_id": 1,
          "expense_type": "Diesel / Fuel",
          "amount_paise": 45000,
          "amount_inr": 450.00,
          "description": "Diesel refill at HP pump",
          "receipt_url": "http://165.22.214.182/storage/expenses/receipt_45.jpg",
          "status": "pending",
          "created_at": "2026-10-19T10:30:00.000000Z",
          "updated_at": "2026-10-19T10:30:00.000000Z"
        }
      ]
    }
  ]
}
```


#### Paginated Response (`200 OK` — when `page` is provided)
```json
{
  "assignments": [ ... ],
  "meta": {
    "current_page": 1,
    "last_page": 5,
    "per_page": 20,
    "total": 98
  }
}
```

#### Flutter / Dart Dio Code Examples
```dart
// Default (all assignments)
final response = await dio.get('/api/assignments', ...);

// Specific day
final response = await dio.get('/api/assignments?date=2026-08-21', ...);

// Trip history with pagination
final response = await dio.get('/api/assignments?scope=past&status=completed&page=1&per_page=20', ...);

// Monthly view
final response = await dio.get('/api/assignments?start_date=2026-08-01&end_date=2026-08-31', ...);
```

---

### 4.7 GET `/api/expense-types`

Fetch active master expense categories for dropdown selection.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Success Response (`200 OK`)
```json
{
  "expense_types": [
    { "id": 1, "name": "Diesel / Fuel" },
    { "id": 2, "name": "Maintenance & Repair" },
    { "id": 3, "name": "Toll Tax" },
    { "id": 4, "name": "Police / Challan" },
    { "id": 5, "name": "Miscellaneous / Extra" }
  ]
}
```

---

### 4.8 POST `/api/finance/expense`

Submit a route trip expense with optional bill/receipt photo.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor (must be assigned to the trip)
- **Content-Type:** `application/json` (no receipt) OR `multipart/form-data` (with receipt)

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `assignment_id` | integer | **Required** | Must exist in `assignments` table (`exists:assignments,id`). Must belong to the user. |
| `expense_type_id` | integer | **Required** | Must exist in `expense_types` table (`exists:expense_types,id`). Fetch from `GET /api/expense-types`. |
| `amount` | numeric | **Required** | Decimal INR value $\ge 0$ (e.g. `450.00` or `450`). No string text or currency symbols. |
| `description` | string | Optional | Notes / description text (nullable). |
| `receipt` | file | Optional | Image file (`jpg, jpeg, png`). Max size: **5120 KB (5 MB)**. Must use multipart. |

#### Request Body Examples

**Option A: JSON Payload (No Receipt File)**
```json
{
  "assignment_id": 12,
  "expense_type_id": 1,
  "amount": 450.00,
  "description": "Diesel refill at HP pump"
}
```

**Option B: Multipart Form (With Receipt Attachment)**
```http
POST /api/finance/expense HTTP/1.1
Content-Type: multipart/form-data; boundary=----WebKitFormBoundary7MA4YWxkTrZu0gW

------WebKitFormBoundary7MA4YWxkTrZu0gW
Content-Disposition: form-data; name="assignment_id"

12
------WebKitFormBoundary7MA4YWxkTrZu0gW
Content-Disposition: form-data; name="expense_type_id"

1
------WebKitFormBoundary7MA4YWxkTrZu0gW
Content-Disposition: form-data; name="amount"

450.00
------WebKitFormBoundary7MA4YWxkTrZu0gW
Content-Disposition: form-data; name="description"

Diesel refill at HP pump
------WebKitFormBoundary7MA4YWxkTrZu0gW
Content-Disposition: form-data; name="receipt"; filename="diesel_bill.jpg"
Content-Type: image/jpeg

<binary image content>
------WebKitFormBoundary7MA4YWxkTrZu0gW--
```

#### Under the Hood Mechanics
1. **Assignment Ownership Check**:
   - If Driver: Checks `assignment->driver_id === $user->id`.
   - If Conductor: Checks `assignment->conductor_id === $user->id`.
   - If mismatch $\to$ throws `403 Forbidden` (`{"success": false, "message": "Unauthorized for this assignment."}`).
2. **Currency Conversion**: Converts decimal INR (`450.00`) to integer paise (`45000`) before storing in PostgreSQL `expenses.amount`.
3. If `receipt` is present, uploads file to public storage disk (`storage/app/public/expenses/`).

#### Success Response (`200 OK`)
```json
{
  "message": "Expense submitted successfully.",
  "expense": {
    "id": 45,
    "assignment_id": 12,
    "expense_type_id": 1,
    "amount": 45000,
    "description": "Diesel refill at HP pump",
    "created_at": "2026-08-21T10:30:00.000000Z"
  }
}
```

#### Error Responses & 422 Triggers
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `403` | User not assigned to the trip | `{"success": false, "message": "Unauthorized for this assignment."}` |
| `404` | Assignment ID does not exist in DB | `{"success": false, "message": "Assignment not found."}` |
| `422` | Missing `assignment_id` | `{"message": "The assignment id field is required.", "errors": {"assignment_id": ["The assignment id field is required."]}}` |
| `422` | `assignment_id` not found in `assignments` | `{"message": "The selected assignment id is invalid.", "errors": {"assignment_id": ["The selected assignment id is invalid."]}}` |
| `422` | `expense_type_id` not found in `expense_types` | `{"message": "The selected expense type id is invalid.", "errors": {"expense_type_id": ["The selected expense type id is invalid."]}}` |
| `422` | `amount` is negative or non-numeric (e.g. `"Rs 450"`) | `{"message": "The amount field must be a number.", "errors": {"amount": ["The amount field must be a number."]}}` |
| `422` | Receipt file size $> 5\text{ MB}$ or wrong extension | `{"message": "The receipt field must not be greater than 5120 kilobytes.", "errors": {"receipt": ["The receipt field must not be greater than 5120 kilobytes."]}}` |

#### Flutter / Dart Dio Code Example
```dart
final formData = FormData.fromMap({
  'assignment_id': 12,
  'expense_type_id': 1,
  'amount': 450.00,
  'description': 'Diesel refill at HP pump',
  if (receiptFile != null)
    'receipt': await MultipartFile.fromFile(
      receiptFile.path,
      filename: 'receipt.jpg',
    ),
});

final response = await dio.post(
  '/api/finance/expense',
  data: formData,
  options: Options(headers: {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  }),
);
```

---

### 4.8.1 PUT `/api/finance/expense/{id}`

Update a previously submitted trip expense (only allowed while status is `pending`).

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor (must be assigned to the trip)
- **Content-Type:** `application/json` (no receipt) OR `multipart/form-data` with `_method=PUT` (when uploading a replacement receipt)

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `expense_type_id` | integer | **Required** | Must exist in `expense_types` table (`exists:expense_types,id`). |
| `amount` | numeric | **Required** | Decimal INR value $\ge 0$ (e.g. `550.00`). Converted to integer paise. |
| `description` | string | Optional | Notes / updated description text. |
| `receipt` | file | Optional | Replacement receipt image (`jpg, jpeg, png`, max 5 MB). Replaces previous file. |

#### Under the Hood Mechanics
1. Verifies crew member is assigned to the trip (`assignment->driver_id === user.id` or `assignment->conductor_id === user.id`).
2. **Audit Guard**: Validates that `expense->status === 'pending'`. If already `approved` or `rejected`, returns `422 Unprocessable Content` (`"Cannot edit expense that has already been approved or rejected."`).
3. If new `receipt` file is provided, removes old file from storage and saves new image.
4. Executes update within database transaction using pessimistic lock (`lockForUpdate()`).

#### Success Response (`200 OK`)
```json
{
  "message": "Expense updated successfully.",
  "expense": {
    "id": 45,
    "assignment_id": 12,
    "expense_type_id": 2,
    "expense_type": "Toll Tax",
    "amount_paise": 55000,
    "amount_inr": 550,
    "description": "Revised toll fee",
    "receipt_url": "http://165.22.214.182/storage/expenses/new_receipt_45.jpg",
    "status": "pending",
    "created_at": "2026-08-21T10:30:00.000000Z",
    "updated_at": "2026-08-21T11:15:00.000000Z"
  }
}
```

---

### 4.9 POST `/api/finance/cash`

Submit collected ticket cash with physical denomination breakdown.

- **Authentication:** Bearer Token
- **Allowed Roles:** **Conductor Only** (`role:Conductor` middleware)
- **Content-Type:** `application/json`

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `assignment_id` | integer | **Required** | Must exist in `assignments` and belong to conductor (`conductor_id == user.id`). |
| `amount` | numeric | **Required** | Total cash collected in decimal INR $\ge 0$. Stored in paise. |
| `denominations` | array of objects | Optional | List of physical note quantities. |
| `denominations.*.denomination` | integer | Required if array present | Note denomination (`500, 200, 100, 50, 20, 10, 5, 2, 1`). |
| `denominations.*.count` | integer | Required if array present | Quantity of notes (integer $\ge 1$). |

#### Request Payload Example
```json
{
  "assignment_id": 12,
  "amount": 4250.00,
  "denominations": [
    { "denomination": 500, "count": 8 },
    { "denomination": 100, "count": 2 },
    { "denomination": 50, "count": 1 }
  ]
}
```

#### Under the Hood Mechanics
1. Enforces Conductor role; Drivers receive `403 Forbidden`.
2. Validates `assignment.conductor_id === $user->id`.
3. Converts `amount` to integer paise ($₹4250.00 \to 425000$).
4. **Denomination Reconciliation Calculation**:
   - Calculates `calculatedAmount = sum(item.denomination * item.count)`.
   - If `calculatedAmount == amount` $\to$ sets `denomination_mismatch: false`.
   - If `calculatedAmount != amount` $\to$ sets `denomination_mismatch: true` (audit flag for supervisor dashboard).
5. In a database transaction (`DB::transaction`), creates `cash_collections` record and individual `cash_denominations` rows.

#### Success Response (`200 OK`)
```json
{
  "message": "Cash collection submitted successfully.",
  "cash_collection": {
    "id": 18,
    "assignment_id": 12,
    "conductor_id": 7,
    "amount": 425000,
    "denominations": [
      { "denomination": 500, "count": 8 },
      { "denomination": 100, "count": 2 },
      { "denomination": 50, "count": 1 }
    ],
    "denomination_mismatch": false,
    "created_at": "2026-08-21T18:00:00.000000Z"
  }
}
```

#### Error Responses & 422 Triggers
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `403` | User has `Driver` role | `{"message": "User does not have the right roles."}` |
| `403` | Conductor is not assigned to this assignment | `{"success": false, "message": "Unauthorized for this assignment."}` |
| `404` | Assignment ID does not exist | `{"success": false, "message": "Assignment not found."}` |
| `422` | Missing `assignment_id` or `amount` | `{"message": "The amount field is required.", "errors": {"amount": ["The amount field is required."]}}` |
| `422` | Malformed denomination object | `{"message": "The denominations.0.count field is required.", "errors": {"denominations.0.count": ["..."]}}` |

---

### 4.9.1 PUT `/api/finance/cash/{id}`

Update a previously submitted trip cash collection and denomination breakdown (only allowed while status is `pending` or `discrepancy`).

- **Authentication:** Bearer Token
- **Allowed Roles:** **Conductor Only** (`role:Conductor` middleware)
- **Content-Type:** `application/json`

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `amount` | numeric | **Required** | Total updated cash collected in decimal INR $\ge 0$. Stored in paise. |
| `denominations` | array of objects | Optional | Updated physical note quantities. |
| `denominations.*.denomination` | integer | Required if array present | Note denomination (`500, 200, 100, 50, 20, 10, 5, 2, 1`). |
| `denominations.*.count` | integer | Required if array present | Quantity of notes (integer $\ge 1$). |
| `notes` | string | Optional | Supervisor or conductor explanation notes. |

#### Under the Hood Mechanics
1. Verifies that the authenticated conductor is the owner of the cash collection (`cashCollection->conductor_id === user.id`).
2. **Audit Guard**: Validates that `cashCollection->status` is `pending` or `discrepancy`. If already `verified`, returns `422 Unprocessable Content` (`"Cannot edit cash collection that has already been verified or locked."`).
3. Re-calculates total against denomination sum; automatically updates `denomination_mismatch` flag.
4. Executes update within database transaction using pessimistic lock (`lockForUpdate()`), updating the `cash_collections` record and rebuilding associated `cash_denominations`.

#### Success Response (`200 OK`)
```json
{
  "message": "Cash collection updated successfully.",
  "cash_collection": {
    "id": 18,
    "assignment_id": 12,
    "conductor_id": 7,
    "amount_paise": 450000,
    "amount_inr": 4500,
    "status": "pending",
    "denomination_mismatch": false,
    "denominations": [
      { "denomination": 500, "count": 9 }
    ],
    "notes": "Corrected bundle count",
    "created_at": "2026-08-21T18:00:00.000000Z",
    "updated_at": "2026-08-21T18:45:00.000000Z"
  }
}
```

---

### 4.10 GET `/api/daily-cash-reports`

Fetch daily settlement reports (Parcha daily cash summaries).

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Under the Hood Mechanics
Fetches all daily cash reports sorted by `report_date` descending.

#### Success Response (`200 OK`)
```json
{
  "daily_cash_reports": [
    {
      "id": 4,
      "report_date": "2026-08-21",
      "buses_operated": 6,
      "gross_balance": 1850000,
      "total_expenses": 320000,
      "srt_tax": 92500,
      "net_balance": 1437500,
      "status": "generated",
      "created_at": "2026-08-21T20:00:00.000000Z"
    }
  ]
}
```
*(All currency balances returned in integer paise: `1437500` paise = ₹14,375.00).*

---

### 4.11 GET `/api/ticket-issuances`

Fetch physical ticket books issued to the authenticated conductor.

- **Authentication:** Bearer Token
- **Allowed Roles:** **Conductor Only** (`role:Conductor` middleware)

#### Request Query Parameters Table
| Parameter | Type | Required / Optional | Description |
| :--- | :--- | :--- | :--- |
| `assignment_id` | integer | Optional | Filter ticket books to a specific route assignment. |

#### Request Query Example
`GET /api/ticket-issuances?assignment_id=12`

#### Under the Hood Mechanics
Scopes query to `where('conductor_id', $request->user()->id)` and eager-loads the `ticketBook` relation.

#### Success Response (`200 OK`)
```json
{
  "ticket_issuances": [
    {
      "id": 2,
      "assignment_id": 12,
      "ticket_book": {
        "id": 1,
        "series_prefix": "TB-A",
        "start_number": 1,
        "end_number": 100,
        "denomination": 25
      },
      "current_ticket_number": 14,
      "status": "active",
      "issued_at": "2026-08-21T06:00:00.000000Z"
    }
  ]
}
```

---

### 4.12 GET `/api/leaves`

List all leave applications submitted by the authenticated user.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Under the Hood Mechanics
Queries `where('user_id', $user->id)->orderBy('created_at', 'desc')`. Dynamically maps stored document paths to full public CDN / storage URLs in `documents` array.

#### Success Response (`200 OK`)
```json
{
  "leaves": [
    {
      "id": 8,
      "start_date": "2026-09-10",
      "end_date": "2026-09-12",
      "reason": "Family function",
      "description": "Attending sister's wedding in hometown.",
      "status": "pending",
      "is_emergency": false,
      "type_label": "Normal",
      "documents": [
        "http://165.22.214.182/storage/leave-documents/doc1.pdf"
      ],
      "created_at": "2026-08-21T14:00:00.000000Z"
    }
  ]
}
```

---

### 4.13 POST `/api/leaves`

Submit a new leave application with optional supporting document attachments.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor
- **Content-Type:** `application/json` (no docs) OR `multipart/form-data` (with file attachments)

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `start_date` | string (`YYYY-MM-DD`) | **Required** | Must be a valid date $\ge$ `today` (`after_or_equal:today`). Past dates are rejected. |
| `end_date` | string (`YYYY-MM-DD`) | **Required** | Must be a valid date $\ge$ `start_date` (`after_or_equal:start_date`). |
| `reason` | string | **Required** | Primary reason category (e.g. `"Medical"`, `"Personal"`, `"Family Function"`). |
| `description` | string | Optional | Detailed explanation / notes (nullable). |
| `is_emergency` | boolean | Optional | `true` or `false` (default `false`). Bypasses 10-day notice rule. |
| `documents` or `documents[]` | file[] | Optional | Array of document files (`jpg, jpeg, png, pdf`). Max size: **5120 KB (5 MB)** per file. |

#### Request Body Examples

**Option A: Normal Leave JSON ($\ge 10$ days ahead, no documents)**
```json
{
  "start_date": "2026-09-15",
  "end_date": "2026-09-18",
  "reason": "Family Vacation",
  "description": "Attending annual festival in hometown",
  "is_emergency": false
}
```

**Option B: Emergency Leave Multipart (< 10 days ahead, with doctor prescription)**
```http
POST /api/leaves HTTP/1.1
Content-Type: multipart/form-data; boundary=----WebKitFormBoundaryLeaveUpload

------WebKitFormBoundaryLeaveUpload
Content-Disposition: form-data; name="start_date"

2026-08-22
------WebKitFormBoundaryLeaveUpload
Content-Disposition: form-data; name="end_date"

2026-08-24
------WebKitFormBoundaryLeaveUpload
Content-Disposition: form-data; name="reason"

Medical Emergency
------WebKitFormBoundaryLeaveUpload
Content-Disposition: form-data; name="description"

Sudden fever and medical doctor consultation
------WebKitFormBoundaryLeaveUpload
Content-Disposition: form-data; name="is_emergency"

1
------WebKitFormBoundaryLeaveUpload
Content-Disposition: form-data; name="documents[]"; filename="medical_certificate.pdf"
Content-Type: application/pdf

<binary PDF content>
------WebKitFormBoundaryLeaveUpload--
```

---

### ⚠️ Strict Leave Business Rules (`LeaveValidationService`)

The backend executes 5 strict business validation rules upon submission. **Failing any of these returns HTTP `422` with a specific error message:**

1. **Rule 0: Date Order & Future Dates**:
   - `start_date` must be today or future (`after_or_equal:today`).
   - `end_date` cannot be earlier than `start_date` (`after_or_equal:start_date`).
   - If `start_date` is after `end_date` $\to$ `422: "Leave end date cannot be prior to start date."`
2. **Rule 1: Maximum 6 Consecutive Days**:
   - A single leave application cannot exceed **6 consecutive calendar days** (`start_date` to `end_date` inclusive $\le 6$).
   - If duration $> 6$ days $\to$ `422: "Maximum 6 consecutive days of leave can be availed."`
3. **Rule 2: 10-Day Advance Notice Requirement**:
   - For regular leaves (`is_emergency: false` or omitted), `start_date` **MUST be at least 10 days in the future** from today (`today.diffInDays(start_date) >= 10`).
   - If applying for leave starting in $< 10$ days without setting emergency flag $\to$ `422: "Leave application must be submitted at least 10 days prior."`
   - *Mobile UX Guide:* If the user selects a start date within the next 10 days, your app UI must prompt them to mark the leave as Emergency (`"is_emergency": true`).
4. **Rule 3: No Overlapping Leave Applications**:
   - A user cannot submit a leave request if they already have an active request (`pending` or `approved`) that overlaps with the requested date range $\to$ `422: "You already have an existing leave request for these dates."`
5. **Rule 4: Maximum 2 Leaves per 6-Month Window**:
   - An employee can only avail a maximum of **2 non-rejected leaves within any rolling 6-month period** $\to$ `422: "You can only avail leave twice in a 6-month period."`

---

#### Success Response (`200 OK`)
```json
{
  "message": "Leave application submitted successfully.",
  "leave": {
    "id": 9,
    "user_id": 5,
    "start_date": "2026-09-15",
    "end_date": "2026-09-18",
    "status": "pending",
    "reason": "Family Vacation",
    "description": "Attending annual festival in hometown",
    "is_emergency": false,
    "type_label": "Normal",
    "documents": [],
    "created_at": "2026-08-21T14:00:00.000000Z"
  }
}
```

#### Error Responses & 422 Triggers
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `422` | Regular leave with $< 10$ days advance notice | `{"message": "Leave application must be submitted at least 10 days prior."}` |
| `422` | Leave duration $> 6$ consecutive days | `{"message": "Maximum 6 consecutive days of leave can be availed."}` |
| `422` | Overlapping pending/approved leave exists | `{"message": "You already have an existing leave request for these dates."}` |
| `422` | Exceeded 2 leaves in rolling 6 months | `{"message": "You can only avail leave twice in a 6-month period."}` |
| `422` | `start_date` is in the past | `{"message": "The start date field must be a date after or equal to today.", "errors": {"start_date": ["The start date field must be a date after or equal to today."]}}` |
| `422` | `end_date` is earlier than `start_date` | `{"message": "The end date field must be a date after or equal to start date.", "errors": {"end_date": ["The end date field must be a date after or equal to start date."]}}` |
| `422` | Document file size $> 5\text{ MB}$ or unsupported format | `{"message": "The documents.0 field must not be greater than 5120 kilobytes.", "errors": {"documents.0": ["..."]}}` |

#### Flutter / Dart Dio Code Example
```dart
// 1. Normal Leave Application (>= 10 days ahead)
final response = await dio.post(
  '/api/leaves',
  data: {
    'start_date': '2026-09-15',
    'end_date': '2026-09-18',
    'reason': 'Family Vacation',
    'description': 'Attending annual festival',
    'is_emergency': false,
  },
  options: Options(headers: {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  }),
);

// 2. Emergency Leave Application (< 10 days ahead with file)
final formData = FormData.fromMap({
  'start_date': '2026-08-22',
  'end_date': '2026-08-24',
  'reason': 'Medical Emergency',
  'description': 'Sudden fever',
  'is_emergency': true,
  if (docFiles != null)
    'documents': [
      for (final file in docFiles)
        await MultipartFile.fromFile(file.path, filename: file.name),
    ],
});

final emergencyResponse = await dio.post(
  '/api/leaves',
  data: formData,
  options: Options(headers: {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  }),
);
```

---

### 4.14 POST `/api/device-tokens`

Register or refresh the Firebase Cloud Messaging (FCM) device token for push notifications.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Parameters Table
| Field | Type | Required / Optional | Validation Rules & Constraints |
| :--- | :--- | :--- | :--- |
| `fcm_token` | string | **Required** | Valid FCM registration token string. |
| `platform` | string | **Required** | Device OS string (`"android"`, max 20 chars). |

#### Request Payload Example
```json
{
  "fcm_token": "eXz9bT890_mock_fcm_token_string_here...",
  "platform": "android"
}
```

#### Under the Hood Mechanics
Executes `DeviceToken::updateOrCreate(['user_id' => $user->id, 'platform' => $platform], ...)` and updates `last_active_at = now()`.

#### Success Response (`201 Created`)
```json
{
  "message": "Device token registered successfully.",
  "token": {
    "id": 11,
    "user_id": 5,
    "platform": "android",
    "fcm_token": "eXz9bT890_mock_fcm_token_string_here...",
    "last_active_at": "2026-08-21T09:05:00.000000Z"
  }
}
```

---

### 4.15 DELETE `/api/device-tokens`

Unregister the device FCM token on logout to prevent unwanted notifications.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Parameters
None.

#### Success Response (`200 OK`)
```json
{
  "message": "Device token removed."
}
```

---

### 4.16 GET `/api/notifications`

Fetch the paginated notification inbox along with total unread count for the authenticated user.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Request Query Parameters Table
| Parameter | Type | Required / Optional | Description |
| :--- | :--- | :--- | :--- |
| `page` | integer | Optional | Pagination page number (defaults to `1`, 20 records per page). |

#### Under the Hood Mechanics
Calculates unread items via `MobileNotification::where('user_id', $user->id)->whereNull('read_at')->count()` and queries inbox via `where('user_id', $user->id)->orderBy('created_at', 'desc')->paginate(20)`.

#### Success Response (`200 OK`)
```json
{
  "unread_count": 3,
  "notifications": {
    "data": [
      {
        "id": 3,
        "title": "New Route Assignment",
        "body": "You have been assigned to Pathankot to Mandi route on 2026-08-22.",
        "type": "assignment",
        "data": {
          "assignment_id": 14
        },
        "read_at": null,
        "created_at": "2026-08-21T08:00:00.000000Z"
      }
    ],
    "current_page": 1,
    "last_page": 1,
    "per_page": 20,
    "total": 1
  }
}
```

---

### 4.17 GET `/api/notifications/unread-count`

Lightweight endpoint for polling unread notification badge counter without payload overhead.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Success Response (`200 OK`)
```json
{
  "unread_count": 3
}
```

---

### 4.18 PATCH `/api/notifications/{id}/read`

Mark a specific notification as read.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request URL Parameters Table
| Parameter | Type | Required / Optional | Description |
| :--- | :--- | :--- | :--- |
| `id` | integer | **Required** | Notification primary key ID. |

#### Under the Hood Mechanics
Executes `MobileNotification::where('user_id', $user->id)->findOrFail($id)` and updates `read_at = now()`. If the notification belongs to another user $\to$ returns `404 Not Found`.

#### Success Response (`200 OK`)
```json
{
  "message": "Notification marked as read."
}
```

#### Error Responses
| Status | Trigger Condition | JSON Response Body |
| :--- | :--- | :--- |
| `404` | Notification ID does not exist or belongs to another user | `{"message": "No query results for model [App\\Models\\MobileNotification] 99"}` |

---

### 4.19 POST `/api/notifications/mark-all-read`

Mark all unread notifications for the authenticated user as read in bulk.

- **Authentication:** Bearer Token
- **Allowed Roles:** Driver, Conductor

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Under the Hood Mechanics
Executes `MobileNotification::where('user_id', $user->id)->whereNull('read_at')->update(['read_at' => now()])`.

#### Success Response (`200 OK`)
```json
{
  "message": "All notifications marked as read."
}
```

---

### 4.20 GET `/api/settings`

Retrieve system settings and dynamic white-label branding including company name and physical address for mobile display.

- **Authentication:** Bearer Token (`auth:sanctum`)
- **Allowed Roles:** Driver, Conductor, Admin, Super Admin

#### Request Headers
| Header | Value | Required |
| :--- | :--- | :--- |
| `Authorization` | `Bearer <sanctum_token>` | Yes |
| `Accept` | `application/json` | Yes |

#### Under the Hood Mechanics
1. Reads `SiteSetting::first()`. If no record exists, defaults company name to `config('app.name')`.
2. Strips HTML tags and normalizes multi-line breaks for `plain_address` while preserving raw HTML in `address`.
3. Attaches `ETag` and `Cache-Control: private, max-age=300, must-revalidate` headers.

#### Success Response (`200 OK`)
```json
{
  "settings": {
    "company_name": "Northern Passengers Bus Service",
    "address": "<p>Near New ISBT, Kangra Road<br>Dharamshala, Himachal Pradesh - 176215</p>",
    "plain_address": "Near New ISBT, Kangra Road\nDharamshala, Himachal Pradesh - 176215",
    "currency": "INR",
    "currency_symbol": "₹",
    "timezone": "Asia/Kolkata",
    "updated_at": "2026-08-12T12:34:50.000000Z"
  }
}
```

#### Flutter / Dart Dio Code Example
```dart
Future<SiteSettings> fetchSettings() async {
  final response = await dio.get('/api/settings');
  final data = response.data['settings'] ?? response.data;
  return SiteSettings.fromJson(data);
}
```

---

### 4.21 GET `/maintenance-preview`

Preview the branded high-tech 3D Bus Service maintenance down page and inspect maintenance mode payload behavior.

- **Authentication:** Public / Unauthenticated
- **Allowed Roles:** Anyone / Monitoring Agents / Web Browsers
- **HTTP Status Returned:** `503 Service Unavailable`

#### Under the Hood Mechanics
1. When the platform is placed in maintenance mode (`php artisan down`), all incoming requests receive an HTTP 503 response.
2. Web browsers requesting HTML receive the customized high-tech 3D Bus Service highway pitstop page (`resources/views/errors/503.blade.php`), displaying the reassuring operator dedication and AI fleet engine tuning messaging.
3. API requests sending `Accept: application/json` receive a clean 503 JSON envelope:
   ```json
   {
     "message": "Service Unavailable",
     "retry_after": null
   }
   ```
4. Mobile clients (Flutter CPMA) encountering HTTP 503 should display an empathetic "Fleet Pitstop Underway" retry modal without logging the crew member out or clearing tokens.

---

## 5. Master Error Code Matrix

| Status Code | Description | Standard Cause | Mitigation on Mobile App |
| :--- | :--- | :--- | :--- |
| `401 Unauthorized` | Missing / Invalid Token or Bad OTP | Token expired or invalid OTP code | Redirect to Login Screen or prompt re-entry |
| `403 Forbidden` | Role or Ownership Mismatch | Driver accessing Conductor cash endpoint OR submitting for another driver's trip | Verify user role before rendering screen; ensure `assignment_id` matches current user |
| `404 Not Found` | Entity Missing | Invalid `assignment_id` or unregistered phone number | Check ID parameter or prompt user to register with admin |
| `422 Unprocessable` | Form Validation or Business Rule Failure | Missing fields, non-numeric amount, notice $< 10$ days, duration $> 6$ days | Show inline form errors or snackbar with `response.data['message']` |
| `429 Too Many Requests`| Rate Limiting | More than 5 OTP requests in 60s | Display countdown timer before retrying OTP |
| `500 Server Error` | Server Exception | Unexpected database or backend crash | Display generic retry dialog and notify backend team |
| `503 Service Unavailable` | Fleet Highway Pitstop / Maintenance | Scheduled database baseline or AI engine warmup | Display "Fleet Pitstop Underway" retry dialog; do not clear auth token |

---

## 6. Summary Route Matrix

| Method | Endpoint | Allowed Roles | Request Content-Type | Main Payload / Parameters |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/api/auth/request-otp` | Driver, Conductor | `application/json` | `{"mobile_number": "..."}` |
| `POST` | `/api/auth/verify-otp` | Driver, Conductor | `application/json` | `{"mobile_number": "...", "otp": "..."}` |
| `POST` | `/api/auth/logout` | Driver, Conductor | None | None |
| `GET` | `/api/settings` | Driver, Conductor, Admin | None | Dynamic company name & address branding |
| `GET` | `/api/capabilities` | Driver, Conductor | None | None |
| `GET` | `/api/profile` | Driver, Conductor | None | Returns profile details and active `documents[]` list |
| `PUT` | `/api/profile` | Driver, Conductor | `json` or `multipart` | Driver: `license_number`, `license_expiry_date`, `mobile_number_2`, optional `license_document`, `aadhaar_document`. Conductor: `mobile_number_2`, optional `aadhaar_document`. |
| `GET` | `/api/profile/documents` | Driver, Conductor | None | List statutory uploaded documents with status and `file_url` |
| `POST` | `/api/profile/documents` | Driver, Conductor | `multipart/form-data` | `document_type`, `file` (max 10MB), `document_number`, `issue_date`, `expiry_date`, `notes` |
| `GET` | `/api/profile/documents/{id}/file` | Driver, Conductor, Admin | None | Stream / download private document file (Owner or Admin only) |
| `DELETE`| `/api/profile/documents/{id}` | Driver, Conductor, Admin | None | Delete document record and purge file from disk (Owner or Admin only) |
| `GET` | `/api/assignments` | Driver, Conductor | None | Default returns all trips (`scope=all`). Returns `schedule` node (`id`, `name`, `departure_time`, `arrival_time`) and synthesized stop timings (`arrival_time`, `departure_time`). Optional query: `scope`, `date`, `start_date`, `end_date`, `status`, `page`, `per_page` |
| `GET` | `/api/expense-types` | Driver, Conductor | None | None |
| `POST` | `/api/finance/expense` | Driver, Conductor | `json` or `multipart` | `assignment_id`, `expense_type_id`, `amount`, `receipt` |
| `PUT` | `/api/finance/expense/{id}` | Driver, Conductor | `json` or `multipart` | `expense_type_id`, `amount`, `description`, `receipt` (pending only) |
| `POST` | `/api/finance/cash` | **Conductor Only** | `application/json` | `assignment_id`, `amount`, `denominations[]` |
| `PUT` | `/api/finance/cash/{id}` | **Conductor Only** | `application/json` | `amount`, `denominations[]`, `notes` (pending/discrepancy only) |
| `GET` | `/api/daily-cash-reports` | Driver, Conductor | None | None |
| `GET` | `/api/ticket-issuances` | **Conductor Only** | None | Optional query: `assignment_id` |
| `GET` | `/api/leaves` | Driver, Conductor | None | None (Auto scoped to user) |
| `POST` | `/api/leaves` | Driver, Conductor | `json` or `multipart` | `start_date`, `end_date`, `reason`, `is_emergency`, `documents[]` |
| `POST` | `/api/device-tokens` | Driver, Conductor | `application/json` | `fcm_token`, `platform` |
| `DELETE`| `/api/device-tokens` | Driver, Conductor | None | None |
| `GET` | `/api/notifications` | Driver, Conductor | None | Optional query: `page` (Returns list + `unread_count`) |
| `GET` | `/api/notifications/unread-count` | Driver, Conductor | None | Returns `{"unread_count": N}` |
| `PATCH` | `/api/notifications/{id}/read` | Driver, Conductor | None | URL parameter: `id` |
| `POST` | `/api/notifications/mark-all-read` | Driver, Conductor | None | Marks all as read |
| `GET` | `/maintenance-preview` | Public / Monitoring | None | Previews custom 503 maintenance page with HTTP 503 Service Unavailable |

