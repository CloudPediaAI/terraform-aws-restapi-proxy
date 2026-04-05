# Create parent resources
resource "aws_api_gateway_resource" "parents" {
  for_each = local.parent_endpoints

  rest_api_id = aws_api_gateway_rest_api.root.id
  path_part   = each.value
  parent_id   = aws_api_gateway_rest_api.root.root_resource_id
}

# Create child resources
resource "aws_api_gateway_resource" "children" {
  for_each = var.api_endpoints

  rest_api_id = aws_api_gateway_rest_api.root.id
  path_part   = each.value.endpoint
  parent_id   = aws_api_gateway_resource.parents[each.value.parent_endpoint].id
}

output "parents" {
  value = aws_api_gateway_resource.parents
}

output "children" {
  value = aws_api_gateway_resource.children
}