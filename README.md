# API Gateway Proxy
This terraform module will create a REST API in AWS API Gateway as Proxy for your API Server

## Usage

### Catch-all HTTP proxy (similar to v1.x)

```hcl
module "api_proxy" {
	source  = "cloudpediaai/restapi-proxy/aws"
	version = "2.0.0"

	api_name    = "rest-api-proxy"
	api_version = "v1"

	api_endpoints = {
		proxy = {
			parent_path   = "/"
			endpoint_name = "{proxy+}"
			method        = "ANY"
			http_url      = "https://example.com"
		}
	}
}
```

### Lambda-backed routes

```hcl
module "api_proxy" {
	source  = "cloudpediaai/restapi-proxy/aws"
	version = "2.0.0"

	api_endpoints = {
		auth_create = {
			parent_path   = "auth"
			endpoint_name = "create"
			method        = "POST"
			lambda_name   = "create-auth-challenge"
		}

		auth_define = {
			parent_path   = "auth"
			endpoint_name = "define"
			method        = "GET"
			lambda_name   = "define-auth-challenge"
		}
	}
}
```


# Links

- [Documentation](https://cloudpedia.ai/terraform-module/aws-restapi-proxy/)
- [Terraform module](https://registry.terraform.io/modules/cloudpediaai/restapi-proxy/aws/latest)
- [GitHub Repo](https://github.com/CloudPediaAI/terraform-aws-restapi-proxy)
- [Changelog](./CHANGELOG.md)

# Release Notes

## Version 2.0.0
Refer [ChangeLog](CHANGELOG.md#200---2026-04-06)

## Version 1.2.2
Refer [ChangeLog](CHANGELOG.md#122---2026-01-05)

## Version 1.2.1 
Refer [ChangeLog](CHANGELOG.md#121---2026-01-05)

## Version 1.1.0 
Refer [ChangeLog](CHANGELOG.md#110---2025-11-14)
