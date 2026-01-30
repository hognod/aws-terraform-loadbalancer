################################################################################
# Load Balancer
################################################################################

resource "aws_lb" "main" {
  name               = var.name
  load_balancer_type = var.load_balancer_type
  internal           = var.internal

  security_groups = var.load_balancer_type == "application" ? var.security_groups : null
  subnets         = length(var.subnet_mappings) == 0 ? var.subnets : null

  enable_deletion_protection = var.enable_deletion_protection

  # NLB/GWLB only
  enable_cross_zone_load_balancing = var.load_balancer_type != "application" ? var.enable_cross_zone_load_balancing : null

  # ALB only
  enable_http2                                    = var.load_balancer_type == "application" ? var.enable_http2 : null
  enable_waf_fail_open                            = var.load_balancer_type == "application" ? var.enable_waf_fail_open : null
  idle_timeout                                    = var.load_balancer_type == "application" ? var.idle_timeout : null
  desync_mitigation_mode                          = var.load_balancer_type == "application" ? var.desync_mitigation_mode : null
  drop_invalid_header_fields                      = var.load_balancer_type == "application" ? var.drop_invalid_header_fields : null
  preserve_host_header                            = var.load_balancer_type == "application" ? var.preserve_host_header : null
  enable_xff_client_port                          = var.load_balancer_type == "application" ? var.enable_xff_client_port : null
  xff_header_processing_mode                      = var.load_balancer_type == "application" ? var.xff_header_processing_mode : null
  client_keep_alive                               = var.load_balancer_type == "application" ? var.client_keep_alive : null

  # ALB/NLB only
  enforce_security_group_inbound_rules_on_private_link_traffic = var.load_balancer_type != "gateway" ? var.enforce_security_group_inbound_rules_on_private_link_traffic : null

  # NLB only
  dns_record_client_routing_policy = var.load_balancer_type == "network" ? var.dns_record_client_routing_policy : null

  ip_address_type = var.ip_address_type

  dynamic "access_logs" {
    for_each = var.access_logs.enabled ? [var.access_logs] : []
    content {
      enabled = access_logs.value.enabled
      bucket  = access_logs.value.bucket
      prefix  = access_logs.value.prefix
    }
  }

  dynamic "connection_logs" {
    for_each = var.load_balancer_type == "application" && var.connection_logs.enabled ? [var.connection_logs] : []
    content {
      enabled = connection_logs.value.enabled
      bucket  = connection_logs.value.bucket
      prefix  = connection_logs.value.prefix
    }
  }

  dynamic "subnet_mapping" {
    for_each = var.subnet_mappings
    content {
      subnet_id            = subnet_mapping.value.subnet_id
      allocation_id        = subnet_mapping.value.allocation_id
      ipv6_address         = subnet_mapping.value.ipv6_address
      private_ipv4_address = subnet_mapping.value.private_ipv4_address
    }
  }

  tags = merge(
    var.tags,
    {
      Name = var.name
    }
  )
}

################################################################################
# Target Groups
################################################################################

resource "aws_lb_target_group" "main" {
  for_each = local.target_groups

  name        = "${var.name}-${each.key}"
  port        = each.value.target_type == "lambda" ? null : each.value.port
  protocol    = each.value.target_type == "lambda" ? null : each.value.protocol
  vpc_id      = each.value.target_type == "lambda" ? null : var.target_group_vpc_id
  target_type = each.value.target_type

  # ALB only
  protocol_version                  = var.load_balancer_type == "application" && each.value.protocol_version != null ? each.value.protocol_version : null
  slow_start                        = var.load_balancer_type == "application" ? each.value.slow_start : null
  load_balancing_algorithm_type     = var.load_balancer_type == "application" ? each.value.load_balancing_algorithm_type : null
  load_balancing_anomaly_mitigation = var.load_balancer_type == "application" ? each.value.load_balancing_anomaly_mitigation : null

  # NLB only
  load_balancing_cross_zone_enabled = var.load_balancer_type == "network" ? each.value.load_balancing_cross_zone_enabled : null
  proxy_protocol_v2                 = var.load_balancer_type == "network" ? each.value.proxy_protocol_v2 : null
  connection_termination            = var.load_balancer_type == "network" ? each.value.connection_termination : null
  preserve_client_ip                = var.load_balancer_type == "network" ? each.value.preserve_client_ip : null

  deregistration_delay                 = each.value.deregistration_delay
  ip_address_type                      = each.value.ip_address_type
  lambda_multi_value_headers_enabled   = each.value.target_type == "lambda" ? each.value.lambda_multi_value_headers_enabled : null

  dynamic "health_check" {
    for_each = length(each.value.health_check) > 0 ? [each.value.health_check] : []
    content {
      enabled             = lookup(health_check.value, "enabled", true)
      healthy_threshold   = lookup(health_check.value, "healthy_threshold", 3)
      unhealthy_threshold = lookup(health_check.value, "unhealthy_threshold", 3)
      timeout             = lookup(health_check.value, "timeout", null)
      interval            = lookup(health_check.value, "interval", 30)
      path                = lookup(health_check.value, "path", null)
      port                = lookup(health_check.value, "port", "traffic-port")
      protocol            = lookup(health_check.value, "protocol", null)
      matcher             = lookup(health_check.value, "matcher", null)
    }
  }

  dynamic "stickiness" {
    for_each = length(each.value.stickiness) > 0 ? [each.value.stickiness] : []
    content {
      enabled         = lookup(stickiness.value, "enabled", false)
      type            = lookup(stickiness.value, "type", "lb_cookie")
      cookie_duration = lookup(stickiness.value, "cookie_duration", 86400)
      cookie_name     = lookup(stickiness.value, "cookie_name", null)
    }
  }

  tags = merge(
    var.tags,
    each.value.tags,
    {
      Name = "${var.name}-${each.key}"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

################################################################################
# Listeners
################################################################################

resource "aws_lb_listener" "main" {
  for_each = local.listeners

  load_balancer_arn = aws_lb.main.arn
  port              = each.value.port
  protocol          = each.value.protocol
  ssl_policy        = each.value.ssl_policy
  certificate_arn   = each.value.certificate_arn
  alpn_policy       = each.value.alpn_policy

  dynamic "default_action" {
    for_each = each.value.default_action != null ? [each.value.default_action] : []
    content {
      type             = default_action.value.type
      target_group_arn = default_action.value.type == "forward" && default_action.value.target_group_name != null ? aws_lb_target_group.main[default_action.value.target_group_name].arn : null
      order            = default_action.value.order

      dynamic "redirect" {
        for_each = default_action.value.redirect != null ? [default_action.value.redirect] : []
        content {
          host        = redirect.value.host
          path        = redirect.value.path
          port        = redirect.value.port
          protocol    = redirect.value.protocol
          query       = redirect.value.query
          status_code = redirect.value.status_code
        }
      }

      dynamic "fixed_response" {
        for_each = default_action.value.fixed_response != null ? [default_action.value.fixed_response] : []
        content {
          content_type = fixed_response.value.content_type
          message_body = fixed_response.value.message_body
          status_code  = fixed_response.value.status_code
        }
      }

      dynamic "forward" {
        for_each = default_action.value.forward != null ? [default_action.value.forward] : []
        content {
          dynamic "target_group" {
            for_each = forward.value.target_groups
            content {
              arn    = aws_lb_target_group.main[target_group.value.target_group_name].arn
              weight = target_group.value.weight
            }
          }
          dynamic "stickiness" {
            for_each = forward.value.stickiness != null ? [forward.value.stickiness] : []
            content {
              enabled  = stickiness.value.enabled
              duration = stickiness.value.duration
            }
          }
        }
      }
    }
  }

  tags = merge(
    var.tags,
    each.value.tags,
    {
      Name = "${var.name}-${each.key}"
    }
  )
}

################################################################################
# Listener Rules
################################################################################

resource "aws_lb_listener_rule" "main" {
  for_each = local.listener_rules

  listener_arn = aws_lb_listener.main[each.value.listener_name].arn
  priority     = each.value.priority

  dynamic "action" {
    for_each = each.value.action != null ? [each.value.action] : []
    content {
      type             = action.value.type
      target_group_arn = action.value.type == "forward" && action.value.target_group_name != null ? aws_lb_target_group.main[action.value.target_group_name].arn : null
      order            = action.value.order

      dynamic "redirect" {
        for_each = action.value.redirect != null ? [action.value.redirect] : []
        content {
          host        = redirect.value.host
          path        = redirect.value.path
          port        = redirect.value.port
          protocol    = redirect.value.protocol
          query       = redirect.value.query
          status_code = redirect.value.status_code
        }
      }

      dynamic "fixed_response" {
        for_each = action.value.fixed_response != null ? [action.value.fixed_response] : []
        content {
          content_type = fixed_response.value.content_type
          message_body = fixed_response.value.message_body
          status_code  = fixed_response.value.status_code
        }
      }

      dynamic "forward" {
        for_each = action.value.forward != null ? [action.value.forward] : []
        content {
          dynamic "target_group" {
            for_each = forward.value.target_groups
            content {
              arn    = aws_lb_target_group.main[target_group.value.target_group_name].arn
              weight = target_group.value.weight
            }
          }
          dynamic "stickiness" {
            for_each = forward.value.stickiness != null ? [forward.value.stickiness] : []
            content {
              enabled  = stickiness.value.enabled
              duration = stickiness.value.duration
            }
          }
        }
      }
    }
  }

  dynamic "condition" {
    for_each = each.value.conditions
    content {
      dynamic "host_header" {
        for_each = condition.value.host_header != null ? [condition.value.host_header] : []
        content {
          values = host_header.value.values
        }
      }

      dynamic "http_header" {
        for_each = condition.value.http_header != null ? [condition.value.http_header] : []
        content {
          http_header_name = http_header.value.http_header_name
          values           = http_header.value.values
        }
      }

      dynamic "http_request_method" {
        for_each = condition.value.http_request_method != null ? [condition.value.http_request_method] : []
        content {
          values = http_request_method.value.values
        }
      }

      dynamic "path_pattern" {
        for_each = condition.value.path_pattern != null ? [condition.value.path_pattern] : []
        content {
          values = path_pattern.value.values
        }
      }

      dynamic "query_string" {
        for_each = condition.value.query_string != null ? condition.value.query_string : []
        content {
          key   = query_string.value.key
          value = query_string.value.value
        }
      }

      dynamic "source_ip" {
        for_each = condition.value.source_ip != null ? [condition.value.source_ip] : []
        content {
          values = source_ip.value.values
        }
      }
    }
  }

  tags = merge(
    var.tags,
    each.value.tags,
    {
      Name = "${var.name}-${each.key}"
    }
  )
}
