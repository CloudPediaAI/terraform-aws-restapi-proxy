# get lambda details
data "aws_lambda_function" "lambda" {
  for_each      = toset(local.unique_lambdas)
  function_name = each.value
}

# Integration Response for GET Methods
resource "aws_api_gateway_integration" "get" {
  for_each = local.get_methods

  depends_on = [aws_api_gateway_method.get]

  http_method = local.http_methods.GET
  resource_id = aws_api_gateway_resource.children[each.key].id
  rest_api_id = aws_api_gateway_rest_api.root.id

  integration_http_method = local.http_methods.POST
  type                    = local.integration_types.AWS_PROXY
  uri                     = data.aws_lambda_function.lambda[each.value.lambda_name].invoke_arn
}

# Integration Response for POST Methods
resource "aws_api_gateway_integration" "post" {
  for_each = local.post_methods

  depends_on = [aws_api_gateway_method.post]

  http_method = local.http_methods.POST
  resource_id = aws_api_gateway_resource.children[each.key].id
  rest_api_id = aws_api_gateway_rest_api.root.id

  integration_http_method = local.http_methods.POST
  type                    = local.integration_types.AWS_PROXY
  uri                     = data.aws_lambda_function.lambda[each.value.lambda_name].invoke_arn
}

# Integration Response for PUT Methods
resource "aws_api_gateway_integration" "put" {
  for_each = local.put_methods

  depends_on = [aws_api_gateway_method.put]

  http_method = local.http_methods.PUT
  resource_id = aws_api_gateway_resource.children[each.key].id
  rest_api_id = aws_api_gateway_rest_api.root.id

  integration_http_method = local.http_methods.POST
  type                    = local.integration_types.AWS_PROXY
  uri                     = data.aws_lambda_function.lambda[each.value.lambda_name].invoke_arn
}

# Integration Response for DELETE Methods
resource "aws_api_gateway_integration" "delete" {
  for_each = local.delete_methods

  depends_on = [aws_api_gateway_method.delete]

  http_method = local.http_methods.DELETE
  resource_id = aws_api_gateway_resource.children[each.key].id
  rest_api_id = aws_api_gateway_rest_api.root.id

  integration_http_method = local.http_methods.POST
  type                    = local.integration_types.AWS_PROXY
  uri                     = data.aws_lambda_function.lambda[each.value.lambda_name].invoke_arn
}

resource "aws_lambda_permission" "all" {
  for_each      = toset(local.unique_lambdas)

  statement_id  = "${var.api_name}-execute-${each.value}"
  action        = "lambda:InvokeFunction"
  function_name = each.value
  principal     = "apigateway.amazonaws.com"

  # The /*/* portion grants access from any method on any resource within the API Gateway "REST API".
  # More: http://docs.aws.amazon.com/apigateway/latest/developerguide/api-gateway-control-access-using-iam-policies-to-invoke-api.html
  # source_arn = "arn:aws:execute-api:${data.aws_region.default.name}:${data.aws_caller_identity.current.account_id}:${aws_api_gateway_rest_api.main.id}/*/${aws_api_gateway_method.method.http_method}${aws_api_gateway_resource.resource.path}"
  source_arn = "${aws_api_gateway_rest_api.root.execution_arn}/*/*"
}
