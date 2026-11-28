# TEAMPURA PORTFOLIO — BSIT 4-Member Portfolio (Opol Community College)

A modern, responsive, drag-and-drop **WordPress + Elementor** portfolio for **Team Teampura** from **Opol Community College (BSIT)**, showcasing our collective projects—highlighted by our live logistics platform [**Dennis Trucking Services (dts-logistics.tech)**](https://dts-logistics.tech)—and dedicated individual portfolios for each member.

> 🌐 **Live Deployed Sites (Render Cloud):**
> - **Live WordPress Portfolio (Team Home):** [**https://teampura-portfolio.onrender.com/**](https://teampura-portfolio.onrender.com/)
> - **Featured Production System (Dennis Trucking Services):** [**https://dts-logistics.tech**](https://dts-logistics.tech)

---

## Team Members & Live Portfolio Pages

| Member | Role | Live Portfolio Page |
| :--- | :--- | :--- |
| **Justin Maurin** | Lead Programmer & Software Developer | [**`https://teampura-portfolio.onrender.com/justin-maurin/`**](https://teampura-portfolio.onrender.com/justin-maurin/) |
| **Mike Iris Ebojo** | Project Manager & Team Coordinator | [**`https://teampura-portfolio.onrender.com/mike-iris-ebojo/`**](https://teampura-portfolio.onrender.com/mike-iris-ebojo/) |
| **Christian Angelo Enerio** | System Analyst & Process Designer | [**`https://teampura-portfolio.onrender.com/christian-angelo-enerio/`**](https://teampura-portfolio.onrender.com/christian-angelo-enerio/) |
| **Rhea Mae Marandang** | Technical Writer & Documentation Specialist | [**`https://teampura-portfolio.onrender.com/rhea-mae-marandang/`**](https://teampura-portfolio.onrender.com/rhea-mae-marandang/) |

---

## Key Features & Architecture
- **100% Drag-and-Drop Editable**: Built on **Astra Theme** + **Elementor** containers and native Image, Heading, Text Editor, and Button widgets.
- **Custom Styles & Animations**: Enqueued cleanly via [`wp-content/mu-plugins/teampura-styles.php`](wp-content/mu-plugins/teampura-styles.php) and [`wp-content/themes/astra/assets/css/teampura-industry.css`](wp-content/themes/astra/assets/css/teampura-industry.css).
- **Dynamic Personal Navigation**: Automatically switches the floating pill header into a personal menu (`Home | Services | About | Skills | Projects | Switch Member | Contact Me`) when viewing an individual member's portfolio.
- **Featured Production System**: Showcases [**Dennis Trucking Services (`https://dts-logistics.tech`)**](https://dts-logistics.tech) with direct live system previews on every member portfolio.
- **Role-Specific Sample Deliverables, Certifications & Printable 1-Page CV**: Each member page features code/architecture, sprint roadmap, system blueprints, or documentation previews, OCC seminars/certifications, and a print-ready 1-page Digital Resume (`@media print`).
- **Included Database Export**: Full WordPress + Elementor database snapshot saved at [`database/professional-portfolio.sql`](database/professional-portfolio.sql).

---

## Local Setup Instructions (Laragon / XAMPP)

1. **Clone the repository** into your web root (e.g., `C:\laragon\www\PROFESSIONAL-PORTFOLIO`):
   ```bash
   git clone https://github.com/occmaurinjustin-prog/teampura-portfolio.git PROFESSIONAL-PORTFOLIO
   ```
2. **Create the MySQL database** named `PROFESSIONAL-PORTFOLIO` (via phpMyAdmin or HeidiSQL).
3. **Import the database** from [`database/professional-portfolio.sql`](database/professional-portfolio.sql) into `PROFESSIONAL-PORTFOLIO`.
4. **Configure `wp-config.php`**:
   - Copy `wp-config-sample.php` to `wp-config.php`.
   - Set `DB_NAME` to `'PROFESSIONAL-PORTFOLIO'`, `DB_USER` to `'root'`, `DB_PASSWORD` to `''`, and `DB_HOST` to `'localhost'`.
5. **Open in Browser**:
   - Visit `http://professional-portfolio.test/` (Laragon auto-virtualhost) or `http://localhost/PROFESSIONAL-PORTFOLIO/`.
   - If migrating to a different local URL, go to **Elementor -> Tools -> Replace URL** or update `siteurl` and `home` in `wp_options`.

---

## ☁️ 100% Free Render Deployment (Self-Contained Docker + Embedded MariaDB)

This repository includes a self-contained **Docker + Embedded Low-Memory MariaDB + WP-CLI** architecture designed specifically for **Render Free Tier (512MB RAM)**:

- **[`Dockerfile`](Dockerfile)**: Packages PHP 8.2, Apache (`mod_rewrite`), WP-CLI, and an ultra-low-memory MariaDB instance (`~55MB RAM`).
- **[`docker-entrypoint.sh`](docker-entrypoint.sh)**: Automatically boots MariaDB, imports [`database/professional-portfolio.sql`](database/professional-portfolio.sql), runs `wp search-replace` to rewrite old Hostinger URLs (`https://dts-logistics.tech/portfolio`) to your Render URL (`RENDER_EXTERNAL_URL`), and regenerates Elementor CSS cache (`wp elementor flush_css`).
- **[`wp-config-render.php`](wp-config-render.php)**: Production WordPress configuration with automatic Reverse Proxy HTTPS detection (`HTTP_X_FORWARDED_PROTO`) to prevent SSL redirect loops on Render.
- **[`healthz.php`](healthz.php)**: Lightweight healthcheck endpoint (`<1KB`) for Render health checks and UptimeRobot / Cron-Job.org keep-alive pings.
- **[`render.yaml`](render.yaml)**: One-click Render Blueprint configuration.

### How to Deploy to Render:
1. Push the latest changes to GitHub:
   ```bash
   git add Dockerfile docker-entrypoint.sh wp-config-render.php healthz.php render.yaml .dockerignore README.md
   git commit -m "feat: add self-contained Render Docker deployment with embedded MariaDB and auto Elementor URL migration"
   git push origin main
   ```
2. Open [**Render Dashboard**](https://dashboard.render.com/) -> Click **+ New** -> **Web Service** (or **Blueprint**).
3. Connect your GitHub repository: **`occmaurinjustin-prog/teampura-portfolio`**.
4. Ensure the settings match:
   - **Runtime**: `Docker`
   - **Region**: `Oregon (US West)` (or `Singapore`)
   - **Instance Type**: `Free`
   - **Advanced -> Health Check Path**: `/healthz.php`
5. Click **Deploy Web Service**. Render will build the container, import the SQL database, rewrite all Elementor links to your new `*.onrender.com` URL, and go live automatically!
