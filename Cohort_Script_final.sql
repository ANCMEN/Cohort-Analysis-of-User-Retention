

WITH users_table AS (
  SELECT
    user_id,
    full_name,
    LOWER(email) AS email,
    signup_source,
    promo_signup_flag,
    to_date(
      regexp_replace(
        regexp_replace(
          regexp_replace(
            regexp_replace(
              SPLIT_PART(TRIM(signup_datetime), ' ', 1),
              '[./]',
              '-',
              'g'
            ),
            '(^|[-/])(\d)(?=[-/])',
            '\10\2',
            'g'
          ),
          '^(\d)(?=-)',
          '0\1'
        ),
        '([-/])25$',
        '\12025'
      ),
      'DD-MM-YYYY'
    ) AS signup_date
  FROM public.cohort_users_raw
),

events_table AS (
  SELECT
    *,
    to_date(
      regexp_replace(
        regexp_replace(
          regexp_replace(
            regexp_replace(
              SPLIT_PART(TRIM(event_datetime), ' ', 1),
              '[./]',
              '-',
              'g'
            ),
            '(^|[-/])(\d)(?=[-/])',
            '\10\2',
            'g'
          ),
          '^(\d)(?=-)',
          '0\1'
        ),
        '([-/])(2[0-9])$',
        '\120\2'
      ),
      'DD-MM-YYYY'
    ) AS event_date
  FROM public.cohort_events_raw
),

base AS (
  SELECT
    ut.user_id,
    ut.promo_signup_flag,

    date_trunc('month', ut.signup_date)::date AS cohort_month,
    date_trunc('month', et.event_date)::date AS event_month,

    (
      extract(year FROM et.event_date) * 12 + extract(month FROM et.event_date)
    ) -
    (
      extract(year FROM ut.signup_date) * 12 + extract(month FROM ut.signup_date)
    ) AS month_offset

  FROM users_table ut
  JOIN events_table et
    ON et.user_id = ut.user_id

  WHERE
    ut.signup_date IS NOT NULL
    AND et.event_date IS NOT NULL
    AND et.event_type IS NOT NULL
    AND et.event_type <> 'test_event'
    AND date_trunc('month', et.event_date)
        BETWEEN '2025-01-01' AND '2025-06-01'
)

SELECT
  promo_signup_flag,
  cohort_month,
  month_offset,
  COUNT(DISTINCT user_id) AS users_total
FROM base
GROUP BY
  promo_signup_flag,
  cohort_month,
  month_offset
ORDER by
  promo_signup_flag,
  cohort_month,
  month_offset;


