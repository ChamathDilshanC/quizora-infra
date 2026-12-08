# Module `app_iam`

The runtime IAM policy of the backend: its bucket prefix, its two queues and the two Bedrock models.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- Global cross-Region inference requires three statements (inference profile, regional model, global model). With it, prompts may be processed in other AWS regions.
