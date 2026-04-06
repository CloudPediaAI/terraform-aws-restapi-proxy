# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-04-06

### Added
- New `api_endpoints` variable to define multiple API resources, methods, and integrations.
- Lambda proxy integrations for method-specific routes (GET/POST/PUT/DELETE) via `lambda_name`.
- Automatic CORS `OPTIONS` method generation per unique `endpoint_path`.
- New Terraform files to separate responsibilities: `apig-resource.tf`, `apig-method.tf`, `apig-int.tf`, `apig-method-any.tf`, `apig-method-options.tf`.

### Changed
- **BREAKING**: The module no longer creates a single catch-all `{proxy+}` resource driven only by `http_endpoint`.
- **BREAKING**: Proxy/Lambda behavior is now configured per entry in `api_endpoints`.
- **BREAKING**: Several API Gateway resource names/addresses changed (for example, `aws_api_gateway_rest_api.restapi_proxy` -> `aws_api_gateway_rest_api.root`), which may cause Terraform to replace resources when upgrading.
- `http_endpoint` is no longer referenced by the module (kept for now, but has no effect).

### Migration Guide
If you are upgrading from `v1.2.2`:

1. Replace `http_endpoint`-only usage with explicit `api_endpoints` entries.
2. For a catch-all HTTP proxy similar to `v1.x`, define an endpoint with `endpoint_name = "{proxy+}"` and `method = "ANY"`:

   ```hcl
   api_endpoints = {
     proxy = {
       parent_path   = "/"
       endpoint_name = "{proxy+}"
       method        = "ANY"
       http_url      = "https://example.com"
     }
   }
   ```

3. For Lambda-backed routes, set `lambda_name` and the desired method:

   ```hcl
   api_endpoints = {
     auth_create = {
       parent_path   = "auth"
       endpoint_name = "create"
       method        = "POST"
       lambda_name   = "create-auth-challenge"
     }
   }
   ```

## [1.2.2] - 2026-01-05

### Changed
- Updated API Gateway deployment redeployment trigger behavior to reduce stale deployments.

## [1.2.1] - 2026-01-05

### Added
- New `binary_media_types` variable to configure binary media types for API Gateway (default: `[]`)
- Support for handling binary content types like `multipart/form-data` through the API Gateway

### Improved
- Enhanced file upload and binary data handling capabilities
- Better support for form submissions with binary content

## [1.1.0] - 2025-11-14

### Added
- New `need_logging` variable to enable/disable API Gateway logging (default: `false`)
- New `cloudwatch_role_arn` variable to specify external CloudWatch IAM role ARN for logging
- Dynamic `access_log_settings` block in API Gateway stage that activates only when `need_logging = true`
- Validation rule for `cloudwatch_role_arn` to ensure it's provided when logging is enabled

### Changed
- **BREAKING**: IAM role and policy creation for CloudWatch logging removed from module
- **BREAKING**: Users must now provide their own CloudWatch IAM role ARN via `cloudwatch_role_arn` variable when enabling logging
- API Gateway account settings (`aws_api_gateway_account`) now uses externally provided IAM role instead of creating one

### Improved
- Resolved account-level resource conflicts when multiple module instances are deployed in the same AWS account
- Prevented unnecessary Terraform updates on `aws_api_gateway_account` resource
- Made logging configuration fully optional to reduce costs when logging is not needed

### Migration Guide
If you're upgrading from v1.0.x and using logging:

1. Create a shared IAM role for API Gateway CloudWatch logging in your root module or separate shared resources:
   ```hcl
   resource "aws_iam_role" "api_gateway_cloudwatch" {
     name = "api-gateway-cloudwatch-global-role"
     assume_role_policy = jsonencode({
       Version = "2012-10-17"
       Statement = [{
         Action = "sts:AssumeRole"
         Effect = "Allow"
         Principal = {
           Service = "apigateway.amazonaws.com"
         }
       }]
     })
   }

   resource "aws_iam_role_policy" "api_gateway_cloudwatch" {
     name = "api-gateway-cloudwatch-policy"
     role = aws_iam_role.api_gateway_cloudwatch.id
     policy = jsonencode({
       Version = "2012-10-17"
       Statement = [{
         Effect = "Allow"
         Action = [
           "logs:CreateLogGroup",
           "logs:CreateLogStream",
           "logs:DescribeLogGroups",
           "logs:DescribeLogStreams",
           "logs:PutLogEvents",
           "logs:GetLogEvents",
           "logs:FilterLogEvents"
         ]
         Resource = "*"
       }]
     })
   }
   ```

2. Update your module calls to pass the role ARN:
   ```hcl
   module "api_proxy" {
     source              = "cloudpediaai/restapi-proxy/aws"
     version             = "1.1.0"
     need_logging        = true
     cloudwatch_role_arn = aws_iam_role.api_gateway_cloudwatch.arn
     # ... other variables
   }
   ```

## [1.0.0] - Initial Release

### Added
- Initial module release with API Gateway REST API proxy functionality
- Support for custom domain names with ACM certificates
- CORS configuration
- CloudWatch logging support
- Route53 DNS integration
- HTTP proxy integration with backend endpoints
