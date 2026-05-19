# HR App — Backend API

Employee-first HR short-video hiring platform backend.  
Built with Express.js, MongoDB Atlas, and Mongoose.

---

## Quick Start

```bash
cd backend
npm install
cp .env.example .env   # fill in your values
npm run dev
```

The server starts on `http://localhost:8080` by default.  
Swagger UI: `http://localhost:8080/api/v1/docs`

---

## Stack

| Tool | Purpose |
|---|---|
| Node.js + Express 5 | HTTP server |
| MongoDB Atlas + Mongoose | Database |
| Joi | Request validation |
| JWT (jsonwebtoken) | Auth tokens |
| Cloudinary | Video storage (Phase 4) |
| Multer | File upload handling |
| Helmet + rate-limit | Security hardening |
| Swagger UI | API documentation |
| nodemon | Hot-reload in development |

---

## Environment Variables

Copy `.env.example` to `.env` and fill in your values:

| Variable | Required | Description |
|---|---|---|
| `PORT` | No | Server port (default: `8080`) |
| `NODE_ENV` | No | `development` or `production` |
| `MONGODB_URI` | Yes | MongoDB Atlas connection string |
| `JWT_SECRET` | Yes | Secret key for signing JWTs |
| `JWT_EXPIRES_IN` | No | Token lifetime (default: `7d`) |
| `CLOUDINARY_CLOUD_NAME` | Phase 4 | Cloudinary cloud name |
| `CLOUDINARY_API_KEY` | Phase 4 | Cloudinary API key |
| `CLOUDINARY_API_SECRET` | Phase 4 | Cloudinary API secret |

---

## Folder Structure

```
backend/
├── src/
│   ├── config/          # env, db, swagger, constants
│   ├── middlewares/     # auth, error handler, 404
│   ├── models/          # Mongoose models
│   ├── modules/         # Feature modules (auth, employee, company, video…)
│   ├── routes/          # Route index (mounts all modules)
│   └── utils/           # asyncHandler, response helpers, pagination
├── .env.example
├── nodemon.json
└── package.json
```

---

## Scripts

| Command | Description |
|---|---|
| `npm run dev` | Start with hot-reload (nodemon, NODE_ENV=development) |
| `npm start` | Start in production mode |

---

## API Reference

All routes are versioned under `/api/v1/`.

Every response uses a consistent envelope:

```json
{
  "success": true,
  "message": "...",
  "data": { ... },
  "error": null
}
```

### Health

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/health` | None | Server + DB status |

---

### Auth

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/auth/register` | None | Register employee or company |
| POST | `/api/v1/auth/login` | None | Login, returns JWT |
| POST | `/api/v1/auth/refresh` | None | Refresh access token |
| POST | `/api/v1/auth/logout` | Bearer | Invalidate refresh token |

**Register body:**
```json
{ "fullName": "Jane Doe", "email": "jane@example.com", "password": "secret123", "role": "employee" }
```
`role` is `"employee"` (default) or `"company"`.

**Login response `data`:**
```json
{ "token": "<access_jwt>", "refreshToken": "<refresh_jwt>", "user": { "_id": "...", "fullName": "Jane Doe", "role": "employee" } }
```

---

### Employee Profile

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/employees/profile` | Bearer (employee) | Get own profile |
| PUT | `/api/v1/employees/profile` | Bearer (employee) | Update profile |

---

### Videos

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/videos/upload` | Bearer (employee) | Upload video to Cloudinary |
| GET | `/api/v1/videos/me` | Bearer (employee) | List own videos |
| GET | `/api/v1/videos/:id` | Bearer | Get single video |
| DELETE | `/api/v1/videos/:id` | Bearer (employee, owner) | Delete own video |

---

### Jobs

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/jobs` | Bearer | Browse all open jobs (paginated) |
| GET | `/api/v1/jobs/:id` | Bearer | Get single job |

---

### Applications

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/applications` | Bearer (employee) | Apply to a job |
| GET | `/api/v1/applications/me` | Bearer (employee) | Own applications (paginated) |

---

### Saved Jobs

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/saved-jobs` | Bearer (employee) | Save a job |
| DELETE | `/api/v1/saved-jobs/:jobId` | Bearer (employee) | Unsave a job |
| GET | `/api/v1/saved-jobs` | Bearer (employee) | List saved jobs (paginated) |

---

### Notifications

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/notifications/me` | Bearer | List own notifications (paginated) |
| PATCH | `/api/v1/notifications/:id/read` | Bearer | Mark one as read |
| PATCH | `/api/v1/notifications/read-all` | Bearer | Mark all as read |
| DELETE | `/api/v1/notifications/:id` | Bearer | Delete one notification |

---

### Company Profile

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/companies/profile` | Bearer (company) | Get own company profile |
| PUT | `/api/v1/companies/profile` | Bearer (company) | Update company profile |

---

### Company Job Management

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/companies/jobs` | Bearer (company) | Create a job posting |
| GET | `/api/v1/companies/jobs` | Bearer (company) | List own jobs (paginated) |
| GET | `/api/v1/companies/jobs/:id` | Bearer (company) | Get single job |
| PUT | `/api/v1/companies/jobs/:id` | Bearer (company) | Update a job |
| DELETE | `/api/v1/companies/jobs/:id` | Bearer (company) | Delete a job |

---

### Company Dashboard

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/companies/dashboard` | Bearer (company) | Aggregated stats (jobs, apps, recent, top) |

---

### Company Applicant Review

| Method | Path | Auth | Description |
|---|---|---|---|
| GET | `/api/v1/companies/applications` | Bearer (company) | List applications for own jobs |
| GET | `/api/v1/companies/applications/:id` | Bearer (company) | View single application |
| PATCH | `/api/v1/companies/applications/:id/status` | Bearer (company) | Update status (`viewed`, `shortlisted`, `rejected`) |

---

## Swagger UI

Available at `/api/v1/docs`.

---

## Development Phases

- [x] Phase 1 — Foundation (Express, MongoDB, error handling, health check)
- [x] Phase 2 — Auth (JWT access + refresh tokens)
- [x] Phase 3 — Employee Profile
- [x] Phase 4 — Video Upload (Cloudinary)
- [x] Phase 5 — Feed & Discovery (job browsing)
- [x] Phase 6 — Applications (apply, list, saved jobs, notifications)
- [x] Phase 7 — Company Role (profile, jobs, applicant review, dashboard)
