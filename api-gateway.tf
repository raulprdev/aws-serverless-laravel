# =============================================================================
# API Gateway HTTP API
# =============================================================================

resource "aws_apigatewayv2_api" "http" {
  for_each = local.enabled_sites

  name          = each.value.name
  protocol_type = "HTTP"

  tags = {
    Site = each.value.name
  }
}

resource "aws_apigatewayv2_stage" "default" {
  for_each = local.enabled_sites

  api_id      = aws_apigatewayv2_api.http[each.key].id
  name        = "$default"
  auto_deploy = true

  tags = {
    Site = each.value.name
  }
}

resource "aws_apigatewayv2_integration" "lambda" {
  for_each = local.enabled_sites

  api_id                 = aws_apigatewayv2_api.http[each.key].id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.web[each.key].invoke_arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "catch_all" {
  for_each = local.enabled_sites

  api_id    = aws_apigatewayv2_api.http[each.key].id
  route_key = "$default"
  target    = "integrations/${aws_apigatewayv2_integration.lambda[each.key].id}"
}

resource "aws_lambda_permission" "api_gateway" {
  for_each = local.enabled_sites

  statement_id  = "AllowAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.web[each.key].function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http[each.key].execution_arn}/*/*"
}