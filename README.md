Cohort Analysis SQL Project
Overview:

This project performs a cohort analysis based on user signup and activity data.
The goal is to analyze user retention over time, segmented by whether users signed up via a promotion.
The output shows how many unique users from each cohort return in subsequent months.

Dataset:

The project uses two main tables:

cohort_users_raw

Contains user information:

user_id – unique user identifier

full_name – user name

email – user email

signup_source – source of registration

promo_signup_flag – whether signup was via promotion

signup_datetime – raw signup timestamp

cohort_events_raw

Contains user activity:

user_id – user identifier

event_type – type of event

event_datetime – raw event timestamp

What the Script Does:

The SQL script performs the following steps:

1. Data Cleaning

Standardizes date formats from inconsistent raw strings

Converts signup_datetime → signup_date

Converts event_datetime → event_date

2. Data Preparation

Joins users with their events

Filters:

removes NULL values

excludes test_event

limits events to Jan–Jun 2025

3. Cohort Construction

Groups users by signup month → cohort_month

Groups activity by event month → event_month

4. Retention Calculation

Calculates month_offset:

month_offset = months_between(event_date, signup_date)

Counts unique active users per cohort per month

Output:

The final result contains:

Column	Description
promo_signup_flag	Promo vs non-promo users
cohort_month	    Month of user signup
month_offset	    Months since signup
users_total	        Number of active users

Example Insight:

With this data, you can answer:

Do promo users retain better than organic users?

How fast does engagement drop after signup?

Which cohort performs best?

How to Run:

Load raw tables:

cohort_users_raw

cohort_events_raw

Run the SQL script:

cohort_Script_final.sql

Use the output for:

cohort heatmaps

retention curves

BI dashboards (Tableau / Power BI)

Tech Stack:

SQL (PostgreSQL-style syntax)

Data cleaning with regexp_replace

Date manipulation with to_date, date_trunc

Notes:

The script assumes messy date formats and normalizes them

Year corrections are handled manually in regex (e.g., 25 → 2025)

Only events within a defined time window are included