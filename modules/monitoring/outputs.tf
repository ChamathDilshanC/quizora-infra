# Module: monitoring
# Purpose: Outputs.
# Author: ChamathDilshanC
# Created: 2026-12-09
# Last Modified: 2026-12-09

output "alerts_topic_arn" {
  description = "SNS topic receiving the alarms."
  value       = aws_sns_topic.alerts.arn
}
