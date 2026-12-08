# Module `network`

A VPC with two public and two private subnets, an internet gateway and an S3 gateway endpoint.

Inputs and outputs are documented in [variables.tf](variables.tf) and [outputs.tf](outputs.tf).

## Notes

- No NAT gateway, to avoid its fixed hourly cost.
- Private subnets have no route to the internet; they hold the database.
