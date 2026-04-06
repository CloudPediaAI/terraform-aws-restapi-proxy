# Create parent resources
resource "aws_api_gateway_resource" "parents" {
  for_each = local.parent_endpoints

  rest_api_id = aws_api_gateway_rest_api.root.id
  path_part   = each.value
  parent_id   = aws_api_gateway_rest_api.root.root_resource_id
}

# Create child resources
resource "aws_api_gateway_resource" "children" {
  for_each = local.options_methods

  rest_api_id = aws_api_gateway_rest_api.root.id
  path_part   = each.value.endpoint_name
  parent_id   = (each.value.parent_path != "/") ? aws_api_gateway_resource.parents[each.value.parent_path].id : aws_api_gateway_rest_api.root.root_resource_id
}

# output "parents_resources" {
#   value = aws_api_gateway_resource.parents
# }

# output "children_resources" {
#   value = aws_api_gateway_resource.children
# }