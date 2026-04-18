# Docker Database

This project now includes a PostgreSQL database that can run with Docker.

## Services
- `postgres`: PostgreSQL 16
- `adminer`: lightweight web UI for quick inspection

## Default credentials
- Database: `smart_home`
- User: `smart_home`
- Password: `smart_home_pass`

## Run
1. Copy `.env.example` to `.env` if you want custom values.
2. Start the stack:

```bash
docker compose up -d
```

3. Open Adminer in the browser:
- http://localhost:8080

## Database schema
The initial schema is created from `db/init.sql` and includes:
- `users`
- `homes`
- `devices`
- `device_state_history`
- `telemetry`

`device_state_history` stores every ON/OFF change with timestamp so you can query:
- when a device was turned on
- when it was turned off
- who/what source triggered the change

If you need exact ON duration later, you can compute it from consecutive history rows or add a backend job to summarize sessions.

## Notes
- Data is persisted in the `postgres_data` volume.
- The app/backend can connect to PostgreSQL on port `5432`.
