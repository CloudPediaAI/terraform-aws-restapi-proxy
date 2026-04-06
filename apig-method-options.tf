# Enable CORS
resource "aws_api_gateway_method" "options" {
  for_each = local.options_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = "OPTIONS"

  authorization = "NONE"
}

resource "aws_api_gateway_integration" "options" {
  for_each = local.options_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = aws_api_gateway_method.options[each.key].http_method

  type = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "options" {
  for_each = local.options_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = aws_api_gateway_method.options[each.key].http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers"     = true,
    "method.response.header.Access-Control-Allow-Methods"     = true,
    "method.response.header.Access-Control-Allow-Origin"      = true,
    "method.response.header.Access-Control-Allow-Credentials" = true
  }
}

resource "aws_api_gateway_integration_response" "options" {
  for_each = local.options_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = aws_api_gateway_method.options[each.key].http_method
  status_code = aws_api_gateway_method_response.options[each.key].status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers"     = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'",
    "method.response.header.Access-Control-Allow-Methods"     = each.value.allow_methods,
    "method.response.header.Access-Control-Allow-Origin"      = var.cors_allowed_origins,
    "method.response.header.Access-Control-Allow-Credentials" = "'true'"
  }
}



# output "options_methods" {
#   value = local.options_methods
# }