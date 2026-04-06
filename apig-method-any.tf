# # Create proxy resource that matches all paths
# resource "aws_api_gateway_resource" "proxy" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   parent_id   = aws_api_gateway_resource.parents[each.value.parent_path].id
#   path_part   = each.value.endpoint_name
# #   path_part   = "{proxy+}"
# }

# Create ANY method to catch all HTTP methods
resource "aws_api_gateway_method" "proxy" {
  for_each = local.any_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = "ANY"

  authorization = "NONE"
  request_parameters = {
    "method.request.path.proxy" = true
  }
}

# Create integration with the EC2 instance
resource "aws_api_gateway_integration" "proxy" {
  for_each = local.any_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = aws_api_gateway_method.proxy[each.key].http_method

  type                    = "HTTP_PROXY"
  integration_http_method = "ANY"
  uri                     = "${var.http_endpoint}/{proxy}"

  request_parameters = {
    "integration.request.path.proxy" = "method.request.path.proxy"
  }

  connection_type = "INTERNET"
}

# Add method response for proxy
resource "aws_api_gateway_method_response" "proxy" {
  for_each = local.any_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = aws_api_gateway_method.proxy[each.key].http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"      = true,
    "method.response.header.Access-Control-Allow-Credentials" = true
  }

  depends_on = [aws_api_gateway_method.proxy]
}

# Add integration response for proxy
resource "aws_api_gateway_integration_response" "proxy" {
  for_each = local.any_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = aws_api_gateway_method.proxy[each.key].http_method
  status_code = aws_api_gateway_method_response.proxy[each.key].status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"      = var.cors_allowed_origins,
    "method.response.header.Access-Control-Allow-Credentials" = "'true'"
  }

  depends_on = [aws_api_gateway_method_response.proxy]
}

# Create root path resource
# resource "aws_api_gateway_method" "proxy_root" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   resource_id = aws_api_gateway_rest_api.root.root_resource_id
#   http_method = "ANY"

#   authorization = "NONE"
# }

# # Create root path integration
# resource "aws_api_gateway_integration" "proxy_root" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   resource_id = aws_api_gateway_rest_api.root.root_resource_id
#   http_method = aws_api_gateway_method.proxy_root[each.key].http_method

#   type                    = "HTTP_PROXY"
#   integration_http_method = "ANY"
#   # Use Elastic IP instead of public DNS to maintain consistent endpoint
#   uri = "${var.http_endpoint}/"

#   connection_type = "INTERNET"
# }

# # Enable CORS
# resource "aws_api_gateway_method" "options" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   resource_id = aws_api_gateway_resource.proxy[each.key].id
#   http_method = "OPTIONS"

#   authorization = "NONE"
# }

# resource "aws_api_gateway_integration" "options" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   resource_id = aws_api_gateway_resource.proxy[each.key].id
#   http_method = aws_api_gateway_method.options[each.key].http_method

#   type = "MOCK"

#   request_templates = {
#     "application/json" = "{\"statusCode\": 200}"
#   }
# }

# resource "aws_api_gateway_method_response" "options" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   resource_id = aws_api_gateway_resource.proxy[each.key].id
#   http_method = aws_api_gateway_method.options[each.key].http_method
#   status_code = "200"

#   response_parameters = {
#     "method.response.header.Access-Control-Allow-Headers"     = true,
#     "method.response.header.Access-Control-Allow-Methods"     = true,
#     "method.response.header.Access-Control-Allow-Origin"      = true,
#     "method.response.header.Access-Control-Allow-Credentials" = true
#   }
# }

# resource "aws_api_gateway_integration_response" "options" {
#   for_each = local.any_methods

#   rest_api_id = aws_api_gateway_rest_api.root.id
#   resource_id = aws_api_gateway_resource.proxy[each.key].id
#   http_method = aws_api_gateway_method.options[each.key].http_method
#   status_code = aws_api_gateway_method_response.options[each.key].status_code

#   response_parameters = {
#     "method.response.header.Access-Control-Allow-Headers"     = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'",
#     "method.response.header.Access-Control-Allow-Methods"     = "'GET,POST,PUT,DELETE,OPTIONS,PATCH'",
#     "method.response.header.Access-Control-Allow-Origin"      = var.cors_allowed_origins,
#     "method.response.header.Access-Control-Allow-Credentials" = "'true'"
#   }
# }
