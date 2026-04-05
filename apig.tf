# Create API Gateway REST API
resource "aws_api_gateway_rest_api" "root" {
  name = var.api_name

  endpoint_configuration {
    types = ["EDGE"]
  }

  binary_media_types = var.binary_media_types

  tags = var.tags
}

# # Create API Gateway deployment
# resource "aws_api_gateway_deployment" "restapi_proxy" {
#   rest_api_id = aws_api_gateway_rest_api.root.id

#   triggers = {
#     redeployment = sha1(jsonencode([
#       aws_api_gateway_rest_api.root,
#       aws_api_gateway_resource.proxy.id,
#       aws_api_gateway_method.proxy.id,
#       aws_api_gateway_integration.proxy.id,
#       aws_api_gateway_integration.proxy.uri,
#       aws_api_gateway_integration.options.id,
#       aws_api_gateway_method.proxy_root.id,
#       aws_api_gateway_integration.proxy_root.id,
#       aws_api_gateway_integration.proxy_root.uri,
#       aws_api_gateway_method.options.id,
#       aws_api_gateway_integration_response.proxy.id,
#       aws_api_gateway_integration_response.options.id
#     ]))
#   }

#   lifecycle {
#     create_before_destroy = true
#   }
# }

# # Create API Gateway stage
# resource "aws_api_gateway_stage" "restapi_proxy" {
#   deployment_id = aws_api_gateway_deployment.restapi_proxy.id
#   rest_api_id   = aws_api_gateway_rest_api.root.id
#   stage_name    = "${terraform.workspace}_${var.api_version}"

#   dynamic "access_log_settings" {
#     for_each = var.need_logging ? [1] : []
#     content {
#       destination_arn = aws_cloudwatch_log_group.restapi_proxy_log_group[0].arn
#       format = jsonencode({
#         requestId      = "$context.requestId"
#         ip             = "$context.identity.sourceIp"
#         requestTime    = "$context.requestTime"
#         httpMethod     = "$context.httpMethod"
#         resourcePath   = "$context.resourcePath"
#         proxyPath      = "$util.escapeJavaScript($context.identity.sourceIp)"
#         status         = "$context.status"
#         protocol       = "$context.protocol"
#         responseLength = "$context.responseLength"
#         userAgent      = "$context.identity.userAgent"
#         path           = "$context.path"
#         request = {
#           proxy       = "$util.escapeJavaScript($input.params('proxy'))"
#           querystring = "$util.escapeJavaScript($input.json('$.querystring'))"
#           path        = "$context.path"
#           headers     = "$util.escapeJavaScript($input.json('$.header'))"
#         }
#       })
#     }
#   }

#   tags = var.tags

#   #   depends_on = [aws_cloudwatch_log_group.api_gateway]
# }

# # Add CloudWatch logging
# resource "aws_api_gateway_method_settings" "restapi_proxy" {
#   count = var.need_logging ? 1 : 0

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   stage_name  = aws_api_gateway_stage.restapi_proxy.stage_name
#   method_path = "*/*"

#   depends_on = [aws_api_gateway_account.restapi_proxy_logging[0]]

#   settings {
#     metrics_enabled    = true
#     logging_level      = var.logging_level
#     data_trace_enabled = true
#     # detailed_metrics_enabled = true
#     throttling_burst_limit = 5000
#     throttling_rate_limit  = 10000
#   }
# }
