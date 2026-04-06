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
  uri                     = "${each.value.http_url}/{proxy}"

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
    "method.response.header.Access-Control-Allow-Headers"     = true,
    "method.response.header.Access-Control-Allow-Methods"     = true,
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
    "method.response.header.Access-Control-Allow-Headers"     = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'",
    "method.response.header.Access-Control-Allow-Methods"     = "'GET,POST,PUT,DELETE,OPTIONS,PATCH'",
    "method.response.header.Access-Control-Allow-Origin"      = var.cors_allowed_origins,
    "method.response.header.Access-Control-Allow-Credentials" = "'true'"
  }

  depends_on = [aws_api_gateway_method_response.proxy]
}
