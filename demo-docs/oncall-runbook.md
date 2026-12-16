# Acme Cloud on-call runbook (fictional demo company)

## Severity
- P1: customers cannot log in or the API returns errors for more than 5 percent of requests.
- P2: one feature is broken, a workaround exists.

## P1 steps
1. Acknowledge the page within 15 minutes.
2. Post in #incident and update the status page every 30 minutes.
3. If there is no fix after 30 minutes, escalate to the SRE lead (rotation in PagerDuty schedule "sre-lead").
4. Roll back the last deploy with `deployctl rollback --service api --to previous`.
5. Write the postmortem within 3 business days.
