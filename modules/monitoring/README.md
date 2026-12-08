# Module `monitoring`

SNS alerts for dead-letter messages, unhealthy compute and API errors, plus a monthly cost budget.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- Confirm the subscription email, or nothing is delivered.
- The budget covers the whole account.
