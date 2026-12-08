# Module `queue`

The `ingest-jobs` and `generate-jobs` SQS queues with their dead-letter queues.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- `max_receive_count` must equal the backend's maximum attempts (3).
