# 📊 IT Ticket Analysis & SLA Performance Dashboard

An end-to-end exploratory data analysis (EDA) and operational reporting project on **97,498 IT support tickets** (spanning 2016–2020), extracted from a **MySQL** database and analyzed in **Jupyter Notebook** using Python (`pandas`, `numpy`, `matplotlib`, and `seaborn`).

---

## 🎥 Video Walkthrough & Demo

Watch a walkthrough of the notebook, SQL data extraction, feature engineering, and visualizations:

* **Video File / Link:** `[Add link to your video or upload it to your repo/release, e.g., ./IT_Ticket_Analysis_Walkthrough.mp4]`
* **What’s Covered:**
  * Connecting to the `IT_Ticket` MySQL database and auditing data quality (0 nulls, 0 duplicates).
  * Engineering date parts (`Year`, `Month`, `Day`, `DayOfWeek`) and tracking SLA breaches against the 3-day target.
  * Exploring ticket volume by priority, severity, request category, and day of week.
  * Analyzing resolution times, customer satisfaction ratings, and feature correlations.

> **Tip for GitHub:** GitHub Markdown does not natively auto-play `.mp4` files inside `README.md`—you can upload the video to a **GitHub Release**, **YouTube**, or **Google Drive**, link it here, and optionally include a clickable thumbnail preview image (`[![Watch the Demo](thumbnail.png)](YOUR_VIDEO_URL)`).

---

## 📌 Executive Summary & Key Insights

* **Dataset Scale:** 97,498 ticket records across 10 core operational attributes (`ID_Ticket`, `Date`, `Employee_ID`, `Agent_ID`, `Request_Category`, `Issue_Type`, `Severity`, `Priority`, `Resolution_Time_Days`, and `Satisfaction_Rate`) with **0 missing values** and **0 duplicate rows**.
* **Most Common Priority:** `3 - High` (35,549 tickets), followed closely by `0 - Unassiged` (29,410 tickets), highlighting a triage/assignment gap worth addressing.
* **Most Common Severity:** `2 - Normal` (88,656 tickets), followed by `3 - Mayor` (4,836) and `1 - Minor` (2,258).
* **Resolution Performance:** Average resolution time is **4.55 days** (median: **4.00 days**, range: **0 to 21 days**), benchmarked against a **3-day SLA threshold**.
* **Customer Satisfaction:** Mean satisfaction score is **4.10 / 5.00** (median: **5.00**), with a clear focus on tracking dissatisfied tickets (`Satisfaction_Rate < 4`).
* **Request Category Share:** Among top request categories, **System** leads (~40.0%), followed by **Login Access** (~29.9%), **Software** (~20.1%), and **Hardware** (~10.0%).
* **Day-of-Week Distribution:** Ticket volume is remarkably balanced across all seven days of the week (~13,700–14,100 tickets per day, ~14.1%–14.4% each).

---

## 🛠️ Tech Stack & Database Workflow

* **Database:** MySQL (`IT_Ticket` database, `tickets` table) queried via `mysql-connector-python` (with a note to consider SQLAlchemy for production pipelines).
* **Data Processing & Feature Engineering:** `pandas` and `numpy` — converting `Date` to `datetime`, standardizing column names, and engineering temporal features (`Year`, `Month`, `Day`, `DayOfWeek`) alongside categorical conversions and SLA breach indicators.
* **Data Visualization:** `matplotlib` and `seaborn` — count plots, monthly time-series trends, resolution time & satisfaction distributions with mean/median/SLA reference lines, SLA breach breakdowns, box plots, priority-vs-severity heatmaps, and correlation matrices.

---

## 📈 Visualizations & Analytical Breakdown

The notebook is organized into structured stages covering data ingestion, auditing, feature engineering, univariate/multivariate exploration, and SLA/satisfaction analysis:

1. **Ticket Volume & Triage Breakdown**
   * **Tickets by Priority & Severity:** Bar charts with exact count labels revealing high-priority volume and unassigned priority tickets (`0 - Unassiged`) alongside unclassified severity (`0 - Unclasified`).
   * **Priority × Severity Heatmap:** Cross-tabulated intensity matrix comparing ticket concentration across priority and severity levels.
   * **Top Request Categories:** Horizontal share chart highlighting system and login access requests.
2. **Temporal Trends**
   * **Monthly Ticket Trend:** Time-series line plot tracking monthly ticket volume fluctuations over time.
   * **Tickets by Day of Week:** Volume and percentage share across Monday–Sunday.
3. **Resolution Time, SLA Breaches & Customer Satisfaction**
   * **Resolution Time Distribution:** Histogram with KDE curve, mean (`4.55` days), median (`4.00` days), and an **SLA = 3 days** benchmark line.
   * **SLA Breach Status:** Overall breach rate (`SLA_Breached`) and stacked/grouped comparisons across priority levels and days of the week.
   * **Customer Satisfaction Distribution & Resolution vs. Satisfaction:** Distribution of satisfaction scores (highlighting dissatisfied tickets) and scatter/strip analysis comparing resolution time against satisfaction ratings and SLA breach status.
   * **Resolution Time by Category & Box Plots:** Spread and outliers across `Request_Category` and `Priority`.
4. **Numerical Feature Correlations**
   * Correlation matrices (full and upper-triangle masked) inspecting linear relationships among numerical variables (`Employee_ID`, `Agent_ID`, `Resolution_Time_Days`, `Satisfaction_Rate`, `Year`, `Day`).

