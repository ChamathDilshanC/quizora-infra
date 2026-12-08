# Module `auth`

Amazon Cognito user pool, hosted sign-in domain and a public web client (authorization code with PKCE).

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- Cognito access tokens carry `client_id`, not `aud`; the backend validates accordingly.
- Email uses Cognito's built-in sender, which has a low daily limit. Configure SES before a public launch.
