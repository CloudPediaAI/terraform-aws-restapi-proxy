terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
      configuration_aliases = [aws.us-east-1, aws]
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "default" {}


locals {
  http_methods = {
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
  all_parent_endpoints = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && endpoint_info.parent_endpoint != null && endpoint_info.parent_endpoint != "")
  }
  parent_endpoints = toset(distinct([for endpoint in values(local.all_parent_endpoints) : endpoint.parent_endpoint]))

  all_child_endpoints = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && endpoint_info.endpoint != null && endpoint_info.endpoint != "")
  }
  child_endpoints = toset(distinct([for endpoint in values(local.all_child_endpoints) : endpoint.endpoint]))

  any_methods = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && (endpoint_info.method=="ANY" || endpoint_info.method == null || endpoint_info.method == ""))
  }

  get_methods = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && endpoint_info.method=="GET")
  }

  post_methods = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && endpoint_info.method=="POST")
  }

  put_methods = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && endpoint_info.method=="PUT")
  }

  delete_methods = {
    for key, endpoint_info in var.api_endpoints : key => endpoint_info if(endpoint_info != null && endpoint_info.method=="DELETE")
  }
}

output "any_methods" {
  value = local.any_methods
}

output "get_methods" {
  value = local.get_methods
}

output "post_methods" {
  value = local.post_methods
}

output "put_methods" {
  value = local.put_methods
}

output "delete_methods" {
  value = local.delete_methods
}