# Catering Boy — Full-Stack Event Staffing Platform

Catering Boy connects customers who need catering staff for **Morning Catering** and **Night Catering** events with registered, Admin-approved catering workers.

## Tech Stack

- **Backend:** Python 3.11+, FastAPI, Uvicorn, Pydantic
- **Database:** SQLite (`PRAGMA foreign_keys = ON`, WAL mode) with versioned SQL migrations (`backend/migrations/001_initial.sql`)
- **Security:** `hashlib.scrypt` password hashing, HMAC-SHA256 `HttpOnly` session cookies, CSRF double-submit token validation, per-IP rate limiting, Pillow image re-encoding & private receipt access control
- **Financial Engine:** Integer-paise (`1 INR = 100 paise`) server-side calculations (`backend/finance.py`)
- **Reports:** PDF (`reportlab`) and Excel (`openpyxl`) worker salary exports (`backend/reports.py`)
- **Frontend:** Responsive HTML5, CSS3, and modular Vanilla JavaScript (`frontend/`)

## Project Structure

```
catering_boy/
├── .env.example
├── requirements.txt
├── README.md
├── backend/
│   ├── config.py
│   ├── database.py
│   ├── finance.py
│   ├── main.py
│   ├── reports.py
│   ├── security.py
│   ├── setup_admin.py
│   ├── migrations/
│   │   └── 001_initial.sql
│   └── routers/
│       ├── admin.py
│       ├── auth.py
│       ├── bookings.py
│       ├── company_events.py
│       ├── engagement.py
│       ├── files.py
│       ├── payments.py
│       ├── public.py
│       └── users.py
├── frontend/
│   ├── index.html
│   ├── css/styles.css
│   └── js/
│       ├── admin.js
│       ├── api.js
│       ├── app.js
│       ├── customer.js
│       └── worker.js
└── tests/
    └── test_all_workflows.py
```

## Local Development Setup

1. **Create a virtual environment and install dependencies:**
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```

2. **Configure environment variables:**
   ```bash
   cp .env.example .env
   python3 -c "import secrets; print(secrets.token_hex(32))"
   ```
   Paste the generated 64-character hex string into `SESSION_SECRET` in `.env`.

3. **Run database migrations & provision the single Owner Admin (`owner@cateringboy.in`):**
   ```bash
   python3 -m backend.setup_admin --init
   ```
   You will be prompted privately to enter a strong password (minimum 8 characters). Once `owner@cateringboy.in` is created, initial setup is permanently disabled and no second Admin account can be created.

4. **Start the application:**
   ```bash
   uvicorn backend.main:app --host 127.0.0.1 --port 8000 --reload
   ```
   Open `http://127.0.0.1:8000` in your browser.

5. **Post-setup Owner Admin configuration:**
   Log in as `owner@cateringboy.in` → **Admin Settings & Privacy**:
   - Upload your real FamApp / FamPay QR code image and enable QR payments.
   - Configure your real support email, phone, WhatsApp number, and business address.
   - Set early cancellation refund %, commitment fee (default ₹20 = `2000` paise), and Financial Privacy (`HIDE` by default).

## Running Automated Tests

```bash
python3 -m unittest discover -s tests -v
```

## Owner Admin Account Recovery

If the Owner Admin password needs to be reset, run the private server-side recovery CLI on the host machine:
```bash
python3 -m backend.setup_admin --recover
```

## Production Deployment

1. Set `APP_ENV=production` and `COOKIE_SECURE=true` in `.env` with a strong `SESSION_SECRET`.
2. Serve behind a TLS-terminating reverse proxy (Nginx or Caddy) so all traffic uses HTTPS.
3. Run Uvicorn behind a process manager (systemd or Supervisor):
   ```bash
   uvicorn backend.main:app --host 127.0.0.1 --port 8000 --workers 2
   ```
4. Ensure `storage/` and `catering_boy.db` are outside any public web root and backed up regularly.

## Database Backup & Recovery

- **Online SQLite backup:**
  ```bash
  sqlite3 catering_boy.db ".backup 'backups/catering_boy_$(date +%F).db'"
  ```
- **Restore from backup:** Stop the application server, copy the verified backup file to `catering_boy.db`, and restart the server.

## External Integrations & Required Credentials

- **In-Website Notifications:** Active out of the box with zero external dependencies.
- **FamApp / FamPay QR Payments:** Uses the Owner Admin-uploaded QR image and manual UTR + receipt verification. No automated FamApp merchant API is claimed or integrated; Admin must verify actual incoming funds in the authorized account before confirming any payment.
- **Optional SMS / WhatsApp / Email Providers:** Configure `SMTP_*`, `WHATSAPP_API_*`, or `SMS_*` variables in `.env` if you connect an external messaging gateway.
