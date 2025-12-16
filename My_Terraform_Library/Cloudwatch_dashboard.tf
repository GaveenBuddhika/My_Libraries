resource "aws_cloudwatch_dashboard" "app_dashboard" {
  dashboard_name = "Wealth-Management-Monitor" # dashboard name

  dashboard_body = jsonencode({
    widgets = [
      # Widget 1: Database Connections (Sum)
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 6
        height = 6
        properties = {
          view   = "singleValue"
          region = "ap-southeast-1"
          title  = "DB Connections"
          metrics = [
            # This line searches for ANY database automatically
            [{ "expression" : "SEARCH('{AWS/RDS,DBInstanceIdentifier} MetricName=\"DatabaseConnections\"', 'Sum', 300)", "label" : "Connections", "id" : "q1" }]
          ]
        }
      },

      # Widget 2: CPU for ALL Instances (Dynamic Search)
      {
        type   = "metric"
        x      = 6
        y      = 0
        width  = 18
        height = 6
        properties = {
          view    = "bar"
          stacked = false
          region  = "ap-southeast-1"
          title   = "CPU Utilization"

          metrics = [
            [{ "expression" : "SEARCH('{AWS/EC2,InstanceId} MetricName=\"CPUUtilization\"', 'Average', 300)", "label" : "CPU", "id" : "q1" }]
          ]
        }
      },

      # Widget 2: Load Balancer Request Count
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          view    = "timeSeries"
          stacked = false
          region  = "ap-southeast-1"
          title   = "ALB Request Count (Sum)"
          period  = 300
          metrics = [
            [ { "expression": "SEARCH('{AWS/ApplicationELB,LoadBalancer} MetricName=\"RequestCount\"', 'Sum', 300)", "label": "Requests", "id": "q1" } ]
          ]
        }
      },

      # Widget 4: HTTP Errors (4xx and 5xx)
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          view    = "timeSeries"
          stacked = false # Set to true if you want to see total errors piled up
          region  = "ap-southeast-1"
          title   = "ALB Error Counts (4xx & 5xx)"
          period  = 300
          metrics = [
            [ { "expression": "SEARCH('{AWS/ApplicationELB,LoadBalancer} MetricName=\"HTTPCode_Target_5XX_Count\"', 'Sum', 300)", "label": "5xx Errors", "id": "q_5xx", "color": "#d62728" } ],
            [ { "expression": "SEARCH('{AWS/ApplicationELB,LoadBalancer} MetricName=\"HTTPCode_Target_4XX_Count\"', 'Sum', 300)", "label": "4xx Errors", "id": "q_4xx", "color": "#ff7f0e" } ]
          ]
        }
      },

      # Widget 5: Healthy Host Count
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          view    = "timeSeries"
          stacked = false
          region  = "ap-southeast-1"
          title   = "Healthy Hosts (Per Target Group)"
          period  = 300
          metrics = [
            [ { "expression": "SEARCH('{AWS/ApplicationELB,TargetGroup,LoadBalancer} MetricName=\"HealthyHostCount\"', 'Average', 300)", "label": "Healthy Hosts", "id": "q_hosts" } ]
          ]
        }
      },

      # Widget 6: RDS CPU Utilization
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          view    = "timeSeries"
          stacked = false
          region  = "ap-southeast-1"
          title   = "RDS CPU Utilization"
          period  = 300
          metrics = [
            [ { "expression": "SEARCH('{AWS/RDS,DBInstanceIdentifier} MetricName=\"CPUUtilization\"', 'Average', 300)", "label": "DB CPU", "id": "q_rds" } ]
          ]
        }
      }
    ]
  })
  
  # lifecycle {
  #   ignore_changes = [
  #     dashboard_body
  #   ]
  # }
}
