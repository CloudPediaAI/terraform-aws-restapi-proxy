terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 6.0"
      configuration_aliases = [aws.us-east-1, aws]
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "default" {}


locals {
  http_methods = {
    ANY     = "ANY",
    GET     = "GET",
    POST    = "POST",
    PUT     = "PUT",
    DELETE  = "DELETE",
    OPTIONS = "OPTIONS"
  }

  integration_types = {
    MOCK       = "MOCK",      # not calling any real backend
    AWS        = "AWS",       # for AWS services
    HTTP       = "HTTP",      # for HTTP backends 
    AWS_PROXY  = "AWS_PROXY"  # for Lambda proxy integration
    HTTP_PROXY = "HTTP_PROXY" # for HTTP proxy integration
  }

  auth_types = {
    NONE    = "NONE",
    TOKEN   = "TOKEN",
    REQUEST = "REQUEST",
    COGNITO = "COGNITO_USER_POOLS"
  }

  method_auth_types = {
    NONE            = "NONE",
    AWSIAM          = "AWS_IAM",
    CUSTOM          = "CUSTOM",
    COGNITO         = "COGNITO_USER_POOLS",
    CROSSACCOUNTIAM = "AWS_CROSS_ACCOUNT_IAM",
    JWT             = "JWT"
  }

  http_status = {
    SUCCESS_200    = "200",
    CLIENT_ERR_400 = "400",
    UNAUTH_401     = "401",
    FORBIDDEN_403  = "403",
    NOT_FOUND_404  = "404",
    SERVER_ERR_500 = "500"
  }
}

locals {
  // preparing schema of all endpoints with all necessary information for resource, method and integration creation
  all_endpoints_draft1 = flatten([
    for key, value in var.api_endpoints : [
      {
        parent_path   = (value.parent_path != null && value.parent_path != "") ? value.parent_path : "/"
        endpoint_name = (value.endpoint_name != null && value.endpoint_name != "") ? value.endpoint_name : key
        endpoint_path = value.parent_path != null && value.parent_path != "" ? "${value.parent_path}/${value.endpoint_name}" : value.endpoint_name
        method        = (value.method != null && value.method != "") ? value.method : "ANY"
        # integration_type = (value.integration_type != null && value.integration_type != "") ? value.integration_type : "HTTP_PROXY"
        lambda_name      = (value.lambda_name != null && value.lambda_name != "") ? value.lambda_name : null
        http_url         = (value.http_url != null && value.http_url != "") ? value.http_url : null
        integration_type = null
      }
    ]
  ])

  all_endpoints = flatten([
    for key, value in local.all_endpoints_draft1 : [
      {
        id               = "${value.endpoint_path}:${value.method}"
        parent_path      = value.parent_path
        endpoint_name    = value.endpoint_name
        # endpoint_name    = (value.method == local.http_methods.ANY) ? "{proxy+}" : value.endpoint_name
        endpoint_path    = value.endpoint_path
        method           = value.method
        lambda_name      = value.lambda_name
        http_url         = value.http_url
        integration_type = (value.lambda_name != null) ? local.integration_types.AWS_PROXY : local.integration_types.HTTP_PROXY
      }
    ]
  ])

  all_parent_endpoints = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.id => endpoint_info if(endpoint_info != null && endpoint_info.parent_path != "/")
  }
  parent_endpoints = toset(distinct([for endpoint in values(local.all_parent_endpoints) : endpoint.parent_path]))

  all_child_endpoints = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.id => endpoint_info if(endpoint_info != null && endpoint_info.method != local.http_methods.ANY)
  }
  child_endpoints = toset(distinct([for endpoint in values(local.all_child_endpoints) : endpoint.endpoint_name]))

  unique_endpoint_paths = toset(distinct([for endpoint in local.all_endpoints : endpoint.endpoint_path]))
  # Unique objects grouped by endpoint_path.
  # If multiple entries share the same endpoint_path (e.g., GET/POST), `methods` is aggregated.
  unique_endpoints = {
    for endpoint_path in local.unique_endpoint_paths : endpoint_path => {
      parent_path   = try(distinct([for endpoint in local.all_endpoints : endpoint.parent_path if endpoint.endpoint_path == endpoint_path])[0], "/")
      endpoint_name = try(distinct([for endpoint in local.all_endpoints : endpoint.endpoint_name if endpoint.endpoint_path == endpoint_path])[0], endpoint_path)
      endpoint_path = endpoint_path
      methods       = join(",", sort(distinct([for endpoint in local.all_endpoints : endpoint.method if endpoint.endpoint_path == endpoint_path])))
    }
  }

  options_methods_draft1 = flatten([
    for key, value in local.unique_endpoints : [
      {
        id               = "${key}"
        parent_path      = value.parent_path
        endpoint_name    = value.endpoint_name
        endpoint_path    = key
        method           = "OPTIONS"
        allow_methods    = (value.methods == local.http_methods.ANY) ? "'GET,POST,PUT,DELETE,OPTIONS,PATCH'" : "'${value.methods},OPTIONS'"
        integration_type = local.integration_types.MOCK
      }
    ]
  ])
  options_methods = {
    for key, endpoint_info in local.options_methods_draft1 : endpoint_info.id => endpoint_info
  }

  any_methods = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.endpoint_path => endpoint_info if(endpoint_info != null && (endpoint_info.method == "ANY" || endpoint_info.method == null || endpoint_info.method == ""))
  }

  get_methods = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.endpoint_path => endpoint_info if(endpoint_info != null && endpoint_info.method == "GET")
  }

  post_methods = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.endpoint_path => endpoint_info if(endpoint_info != null && endpoint_info.method == "POST")
  }

  put_methods = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.endpoint_path => endpoint_info if(endpoint_info != null && endpoint_info.method == "PUT")
  }

  delete_methods = {
    for key, endpoint_info in local.all_endpoints : endpoint_info.endpoint_path => endpoint_info if(endpoint_info != null && endpoint_info.method == "DELETE")
  }

  unique_lambdas = distinct([
    for endpoint in local.all_endpoints : endpoint.lambda_name
    if endpoint.lambda_name != null && endpoint.lambda_name != ""
  ])
}

# output "parent_endpoints" {
#   value = local.parent_endpoints
# }

# output "child_endpoints" {
#   value = local.child_endpoints
# }

# output "any_methods" {
#   value = local.any_methods
# }

# output "get_methods" {
#   value = local.get_methods
# }

# output "post_methods" {
#   value = local.post_methods
# }

# output "put_methods" {
#   value = local.put_methods
# }

# output "delete_methods" {
#   value = local.delete_methods
# }

# output "options_methods" {
#   value = local.options_methods
# }
