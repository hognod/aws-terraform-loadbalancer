locals {
  ################################################################################
  # Target Groups
  ################################################################################

  target_groups = {
    for idx, name in var.target_group_names : name => {
      port                                 = length(var.target_group_ports) > idx ? var.target_group_ports[idx] : null
      protocol                             = length(var.target_group_protocols) > idx ? var.target_group_protocols[idx] : null
      protocol_version                     = length(var.target_group_protocol_versions) > idx ? var.target_group_protocol_versions[idx] : null
      target_type                          = length(var.target_group_target_types) > idx ? var.target_group_target_types[idx] : "instance"
      deregistration_delay                 = length(var.target_group_deregistration_delays) > idx ? var.target_group_deregistration_delays[idx] : 300
      slow_start                           = length(var.target_group_slow_starts) > idx ? var.target_group_slow_starts[idx] : 0
      load_balancing_algorithm_type        = length(var.target_group_load_balancing_algorithm_types) > idx ? var.target_group_load_balancing_algorithm_types[idx] : null
      load_balancing_cross_zone_enabled    = length(var.target_group_load_balancing_cross_zone_enabled) > idx ? var.target_group_load_balancing_cross_zone_enabled[idx] : null
      load_balancing_anomaly_mitigation    = length(var.target_group_load_balancing_anomaly_mitigations) > idx ? var.target_group_load_balancing_anomaly_mitigations[idx] : null
      ip_address_type                      = length(var.target_group_ip_address_types) > idx ? var.target_group_ip_address_types[idx] : null
      proxy_protocol_v2                    = length(var.target_group_proxy_protocol_v2s) > idx ? var.target_group_proxy_protocol_v2s[idx] : null
      connection_termination               = length(var.target_group_connection_terminations) > idx ? var.target_group_connection_terminations[idx] : null
      preserve_client_ip                   = length(var.target_group_preserve_client_ips) > idx ? var.target_group_preserve_client_ips[idx] : null
      lambda_multi_value_headers_enabled   = length(var.target_group_lambda_multi_value_headers_enabled) > idx ? var.target_group_lambda_multi_value_headers_enabled[idx] : null
      health_check                         = lookup(var.target_group_health_checks, name, {})
      stickiness                           = lookup(var.target_group_stickiness, name, {})
      tags                                 = lookup(var.target_group_tags, name, {})
    }
  }

  ################################################################################
  # Listeners
  ################################################################################

  listeners = {
    for idx, name in var.listener_names : name => {
      port            = var.listener_ports[idx]
      protocol        = length(var.listener_protocols) > idx ? var.listener_protocols[idx] : null
      ssl_policy      = length(var.listener_ssl_policies) > idx ? (var.listener_ssl_policies[idx] != "" ? var.listener_ssl_policies[idx] : null) : null
      certificate_arn = length(var.listener_certificate_arns) > idx ? (var.listener_certificate_arns[idx] != "" ? var.listener_certificate_arns[idx] : null) : null
      alpn_policy     = length(var.listener_alpn_policies) > idx ? (var.listener_alpn_policies[idx] != "" ? var.listener_alpn_policies[idx] : null) : null
      default_action  = lookup(var.listener_default_actions, name, null)
      tags            = lookup(var.listener_tags, name, {})
    }
  }

  ################################################################################
  # Listener Rules
  ################################################################################

  listener_rules = {
    for idx, name in var.listener_rule_names : name => {
      listener_name = var.listener_rule_listener_names[idx]
      priority      = var.listener_rule_priorities[idx]
      action        = lookup(var.listener_rule_actions, name, null)
      conditions    = lookup(var.listener_rule_conditions, name, [])
      tags          = lookup(var.listener_rule_tags, name, {})
    }
  }
}
