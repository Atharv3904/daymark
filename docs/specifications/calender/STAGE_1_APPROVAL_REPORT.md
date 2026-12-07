What we approved in Stage 1

1. Day-state precedence: No Scheduled Tasks → Completed (Manual) → Completed (Automatic, ≥80%) → Missed → Pending → Partial.
2. Manual completion: Allowed for past/current eligible dates, not future dates. It must not modify task records or completion history.
3. Undo: Removes the manual completion record.
4. API endpoints:
   - GET /api/v1/calendar/month?year=&month=
   - GET /api/v1/calendar/week?date=
   - GET /api/v1/calendar/day?date=
   - PUT /api/v1/calendar/days/{date}/manual-completion
   - DELETE /api/v1/calendar/days/{date}/manual-completion
5. Response contract: Date, status, completion percentage, task counts, manual completion, and completion source.
6. Timezone: Use profiles.timezone, date-only YYYY-MM-DD, and Monday–Sunday weeks.
7. Persistence proposal: manual_day_completions table with a unique (user_id, local_date) constraint. This still needs verification against existing backend conventions.
