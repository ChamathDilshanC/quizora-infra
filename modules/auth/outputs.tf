# Module: auth
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "issuer_uri" {
  description = "JWT issuer; the backend's JWT_ISSUER_URI."
  value       = "https://cognito-idp.${data.aws_region.current.region}.amazonaws.com/${aws_cognito_user_pool.this.id}"
}

output "client_id" {
  description = "Web app client ID; the backend's JWT_CLIENT_ID and the frontend's client ID."
  value       = aws_cognito_user_pool_client.web.id
}

output "user_pool_id" {
  description = "Cognito user pool ID."
  value       = aws_cognito_user_pool.this.id
}

output "hosted_domain" {
  description = "Base URL of the hosted sign-in pages."
  value       = "https://${aws_cognito_user_pool_domain.this.domain}.auth.${data.aws_region.current.region}.amazoncognito.com"
}
