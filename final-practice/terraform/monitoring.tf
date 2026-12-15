data "aws_caller_identity" "current" {}

resource "aws_kms_key" "alerts" {
  description             = "Encryption key for application alerts"
  enable_key_rotation     = true
  deletion_window_in_days = 7

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AccountAdministration"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "CloudWatchNotifications"
        Effect = "Allow"
        Principal = {
          Service = "cloudwatch.amazonaws.com"
        }
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_sns_topic" "alerts" {
  name              = "${var.project}-alerts"
  kms_master_key_id = aws_kms_key.alerts.arn

  tags = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "application_health" {
  alarm_name          = "${var.project}-application-health"
  alarm_description   = "Application health endpoint failed for two consecutive minutes"
  namespace           = "ACS730/Application"
  metric_name         = "ApplicationHealthy"
  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching"
  actions_enabled     = true

  dimensions = {
    Application = "acs730-web"
  }

  alarm_actions = [aws_sns_topic.alerts.arn]
  ok_actions    = [aws_sns_topic.alerts.arn]

  tags = local.common_tags
}

output "application_alarm_name" {
  value = aws_cloudwatch_metric_alarm.application_health.alarm_name
}

output "alerts_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
