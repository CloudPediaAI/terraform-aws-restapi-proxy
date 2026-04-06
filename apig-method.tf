resource "aws_api_gateway_method" "get" {
  for_each = local.get_methods

  authorization    = "NONE"

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = local.http_methods.GET
}

resource "aws_api_gateway_method" "post" {
  for_each = local.post_methods

  authorization    = "NONE"

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = local.http_methods.POST
}

resource "aws_api_gateway_method" "put" {
  for_each = local.put_methods

  authorization    = "NONE"

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = local.http_methods.PUT
}

resource "aws_api_gateway_method" "delete" {
  for_each = local.delete_methods

  authorization    = "NONE"

  rest_api_id = aws_api_gateway_rest_api.root.id
  resource_id = aws_api_gateway_resource.children[each.key].id
  http_method = local.http_methods.DELETE
}
