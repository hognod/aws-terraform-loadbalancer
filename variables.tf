################################################################################
# Load Balancer
################################################################################

variable "name" {
  description = <<-EOF
    Name of the load balancer.
    Example: "my-alb"
  EOF
  type        = string
}

variable "load_balancer_type" {
  description = <<-EOF
    Type of load balancer.
    Valid values: "application", "network", "gateway"
    Example: "application"
  EOF
  type        = string
  default     = "application"

  validation {
    condition     = contains(["application", "network", "gateway"], var.load_balancer_type)
    error_message = "load_balancer_type must be one of: application, network, gateway"
  }
}

variable "internal" {
  description = <<-EOF
    If true, the load balancer will be internal.
    Example: false
  EOF
  type        = bool
  default     = false
}

variable "security_groups" {
  description = <<-EOF
    List of security group IDs for the load balancer (ALB only).
    Example: ["sg-0123456789abcdef0"]
  EOF
  type        = list(string)
  default     = []
}

variable "subnets" {
  description = <<-EOF
    List of subnet IDs for the load balancer.
    Example: ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  EOF
  type        = list(string)
  default     = []
}

variable "enable_deletion_protection" {
  description = <<-EOF
    If true, deletion protection will be enabled.
    Example: false
  EOF
  type        = bool
  default     = false
}

variable "enable_cross_zone_load_balancing" {
  description = <<-EOF
    If true, cross-zone load balancing will be enabled (NLB/GWLB).
    Example: true
  EOF
  type        = bool
  default     = true
}

variable "enable_http2" {
  description = <<-EOF
    If true, HTTP/2 will be enabled (ALB only).
    Example: true
  EOF
  type        = bool
  default     = true
}

variable "enable_waf_fail_open" {
  description = <<-EOF
    If true, WAF fail open will be enabled (ALB only).
    Example: false
  EOF
  type        = bool
  default     = false
}

variable "idle_timeout" {
  description = <<-EOF
    The time in seconds that the connection is allowed to be idle (ALB only).
    Example: 60
  EOF
  type        = number
  default     = 60
}

variable "ip_address_type" {
  description = <<-EOF
    The type of IP addresses used by the subnets.
    Valid values: "ipv4", "dualstack", "dualstack-without-public-ipv4"
    Example: "ipv4"
  EOF
  type        = string
  default     = "ipv4"
}

variable "desync_mitigation_mode" {
  description = <<-EOF
    How the load balancer handles requests that might pose a security risk (ALB only).
    Valid values: "monitor", "defensive", "strictest"
    Example: "defensive"
  EOF
  type        = string
  default     = "defensive"
}

variable "drop_invalid_header_fields" {
  description = <<-EOF
    If true, invalid header fields will be dropped (ALB only).
    Example: false
  EOF
  type        = bool
  default     = false
}

variable "preserve_host_header" {
  description = <<-EOF
    If true, the host header will be preserved (ALB only).
    Example: false
  EOF
  type        = bool
  default     = false
}

variable "enable_xff_client_port" {
  description = <<-EOF
    If true, X-Forwarded-For client port will be enabled (ALB only).
    Example: false
  EOF
  type        = bool
  default     = false
}

variable "xff_header_processing_mode" {
  description = <<-EOF
    How the load balancer modifies the X-Forwarded-For header (ALB only).
    Valid values: "append", "preserve", "remove"
    Example: "append"
  EOF
  type        = string
  default     = "append"
}

variable "enforce_security_group_inbound_rules_on_private_link_traffic" {
  description = <<-EOF
    Whether inbound security group rules are enforced for PrivateLink traffic (ALB/NLB).
    Valid values: "on", "off"
    Example: "off"
  EOF
  type        = string
  default     = null
}

variable "client_keep_alive" {
  description = <<-EOF
    Client keep alive value in seconds (ALB only).
    Example: 3600
  EOF
  type        = number
  default     = 3600
}

variable "dns_record_client_routing_policy" {
  description = <<-EOF
    How traffic is distributed among the load balancer Availability Zones (NLB only).
    Valid values: "any_availability_zone", "availability_zone_affinity", "partial_availability_zone_affinity"
    Example: null
  EOF
  type        = string
  default     = null
}

variable "access_logs" {
  description = <<-EOF
    Access logs configuration.
    Example: {
      enabled = true
      bucket  = "my-logs-bucket"
      prefix  = "alb-logs"
    }
  EOF
  type = object({
    enabled = optional(bool, false)
    bucket  = optional(string, "")
    prefix  = optional(string, "")
  })
  default = {}
}

variable "connection_logs" {
  description = <<-EOF
    Connection logs configuration (ALB only).
    Example: {
      enabled = true
      bucket  = "my-logs-bucket"
      prefix  = "alb-connection-logs"
    }
  EOF
  type = object({
    enabled = optional(bool, false)
    bucket  = optional(string, "")
    prefix  = optional(string, "")
  })
  default = {}
}

variable "subnet_mappings" {
  description = <<-EOF
    List of subnet mapping configurations.
    Example: [
      {
        subnet_id            = "subnet-0123456789abcdef0"
        allocation_id        = "eipalloc-0123456789abcdef0"
        private_ipv4_address = "10.0.1.10"
      }
    ]
  EOF
  type = list(object({
    subnet_id            = string
    allocation_id        = optional(string)
    ipv6_address         = optional(string)
    private_ipv4_address = optional(string)
  }))
  default = []
}

################################################################################
# Target Groups
################################################################################

variable "target_group_names" {
  description = <<-EOF
    List of target group names.
    Example: ["web-tg", "api-tg"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_ports" {
  description = <<-EOF
    List of ports for target groups.
    Example: [80, 8080]
  EOF
  type        = list(number)
  default     = []
}

variable "target_group_protocols" {
  description = <<-EOF
    List of protocols for target groups.
    Valid values: "HTTP", "HTTPS", "TCP", "TLS", "UDP", "TCP_UDP", "GENEVE"
    Example: ["HTTP", "HTTP"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_protocol_versions" {
  description = <<-EOF
    List of protocol versions for target groups (ALB only).
    Valid values: "HTTP1", "HTTP2", "GRPC"
    Example: ["HTTP1", "HTTP1"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_vpc_id" {
  description = <<-EOF
    VPC ID for target groups.
    Example: "vpc-0123456789abcdef0"
  EOF
  type        = string
  default     = null
}

variable "target_group_target_types" {
  description = <<-EOF
    List of target types for target groups.
    Valid values: "instance", "ip", "lambda", "alb"
    Example: ["instance", "ip"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_deregistration_delays" {
  description = <<-EOF
    List of deregistration delay values in seconds.
    Example: [300, 300]
  EOF
  type        = list(number)
  default     = []
}

variable "target_group_slow_starts" {
  description = <<-EOF
    List of slow start duration values in seconds (ALB only).
    Example: [0, 0]
  EOF
  type        = list(number)
  default     = []
}

variable "target_group_load_balancing_algorithm_types" {
  description = <<-EOF
    List of load balancing algorithm types (ALB only).
    Valid values: "round_robin", "least_outstanding_requests", "weighted_random"
    Example: ["round_robin", "round_robin"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_load_balancing_cross_zone_enabled" {
  description = <<-EOF
    List of cross-zone load balancing enabled values (NLB only).
    Valid values: "true", "false", "use_load_balancer_configuration"
    Example: ["use_load_balancer_configuration"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_load_balancing_anomaly_mitigations" {
  description = <<-EOF
    List of anomaly mitigation enabled values (ALB only).
    Valid values: "on", "off"
    Example: ["off", "off"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_ip_address_types" {
  description = <<-EOF
    List of IP address types for target groups.
    Valid values: "ipv4", "ipv6"
    Example: ["ipv4", "ipv4"]
  EOF
  type        = list(string)
  default     = []
}

variable "target_group_proxy_protocol_v2s" {
  description = <<-EOF
    List of proxy protocol v2 enabled values (NLB only).
    Example: [false, false]
  EOF
  type        = list(bool)
  default     = []
}

variable "target_group_connection_terminations" {
  description = <<-EOF
    List of connection termination enabled values (NLB only).
    Example: [false, false]
  EOF
  type        = list(bool)
  default     = []
}

variable "target_group_preserve_client_ips" {
  description = <<-EOF
    List of preserve client IP enabled values (NLB only).
    Example: [true, true]
  EOF
  type        = list(bool)
  default     = []
}

variable "target_group_lambda_multi_value_headers_enabled" {
  description = <<-EOF
    List of lambda multi value headers enabled values.
    Example: [false, false]
  EOF
  type        = list(bool)
  default     = []
}

variable "target_group_health_checks" {
  description = <<-EOF
    Map of target group names to health check configurations.
    Example: {
      "web-tg" = {
        enabled             = true
        healthy_threshold   = 3
        unhealthy_threshold = 3
        timeout             = 5
        interval            = 30
        path                = "/health"
        port                = "traffic-port"
        protocol            = "HTTP"
        matcher             = "200-299"
      }
    }
  EOF
  type = map(object({
    enabled             = optional(bool, true)
    healthy_threshold   = optional(number, 3)
    unhealthy_threshold = optional(number, 3)
    timeout             = optional(number)
    interval            = optional(number, 30)
    path                = optional(string)
    port                = optional(string, "traffic-port")
    protocol            = optional(string)
    matcher             = optional(string)
  }))
  default = {}
}

variable "target_group_stickiness" {
  description = <<-EOF
    Map of target group names to stickiness configurations.
    Example: {
      "web-tg" = {
        enabled         = true
        type            = "lb_cookie"
        cookie_duration = 86400
        cookie_name     = ""
      }
    }
  EOF
  type = map(object({
    enabled         = optional(bool, false)
    type            = optional(string, "lb_cookie")
    cookie_duration = optional(number, 86400)
    cookie_name     = optional(string)
  }))
  default = {}
}

variable "target_group_tags" {
  description = <<-EOF
    Map of target group names to additional tags.
    Example: {
      "web-tg" = { Service = "web" }
      "api-tg" = { Service = "api" }
    }
  EOF
  type        = map(map(string))
  default     = {}
}

################################################################################
# Listeners
################################################################################

variable "listener_names" {
  description = <<-EOF
    List of listener names (used as identifiers).
    Example: ["http", "https"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_ports" {
  description = <<-EOF
    List of ports for listeners.
    Example: [80, 443]
  EOF
  type        = list(number)
  default     = []
}

variable "listener_protocols" {
  description = <<-EOF
    List of protocols for listeners.
    Valid values: "HTTP", "HTTPS", "TCP", "TLS", "UDP", "TCP_UDP"
    Example: ["HTTP", "HTTPS"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_ssl_policies" {
  description = <<-EOF
    List of SSL policies for listeners (HTTPS/TLS only).
    Example: ["", "ELBSecurityPolicy-TLS13-1-2-2021-06"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_certificate_arns" {
  description = <<-EOF
    List of certificate ARNs for listeners (HTTPS/TLS only).
    Example: ["", "arn:aws:acm:ap-northeast-2:123456789012:certificate/12345678-1234-1234-1234-123456789012"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_alpn_policies" {
  description = <<-EOF
    List of ALPN policies for listeners (TLS only).
    Valid values: "HTTP1Only", "HTTP2Only", "HTTP2Optional", "HTTP2Preferred", "None"
    Example: ["", "HTTP2Preferred"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_default_actions" {
  description = <<-EOF
    Map of listener names to default action configurations.
    Example: {
      "http" = {
        type = "redirect"
        redirect = {
          port        = "443"
          protocol    = "HTTPS"
          status_code = "HTTP_301"
        }
      }
      "https" = {
        type             = "forward"
        target_group_name = "web-tg"
      }
    }
  EOF
  type = map(object({
    type              = string
    target_group_name = optional(string)
    order             = optional(number)
    redirect = optional(object({
      host        = optional(string)
      path        = optional(string)
      port        = optional(string)
      protocol    = optional(string)
      query       = optional(string)
      status_code = string
    }))
    fixed_response = optional(object({
      content_type = string
      message_body = optional(string)
      status_code  = optional(string)
    }))
    forward = optional(object({
      target_groups = list(object({
        target_group_name = string
        weight            = optional(number)
      }))
      stickiness = optional(object({
        enabled  = bool
        duration = number
      }))
    }))
  }))
  default = {}
}

variable "listener_tags" {
  description = <<-EOF
    Map of listener names to additional tags.
    Example: {
      "http"  = { Protocol = "HTTP" }
      "https" = { Protocol = "HTTPS" }
    }
  EOF
  type        = map(map(string))
  default     = {}
}

################################################################################
# Listener Rules
################################################################################

variable "listener_rule_names" {
  description = <<-EOF
    List of listener rule names (used as identifiers).
    Example: ["api-rule", "static-rule"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_rule_listener_names" {
  description = <<-EOF
    List of listener names for each rule.
    Example: ["https", "https"]
  EOF
  type        = list(string)
  default     = []
}

variable "listener_rule_priorities" {
  description = <<-EOF
    List of priorities for listener rules.
    Example: [100, 200]
  EOF
  type        = list(number)
  default     = []
}

variable "listener_rule_actions" {
  description = <<-EOF
    Map of listener rule names to action configurations.
    Example: {
      "api-rule" = {
        type              = "forward"
        target_group_name = "api-tg"
      }
    }
  EOF
  type = map(object({
    type              = string
    target_group_name = optional(string)
    order             = optional(number)
    redirect = optional(object({
      host        = optional(string)
      path        = optional(string)
      port        = optional(string)
      protocol    = optional(string)
      query       = optional(string)
      status_code = string
    }))
    fixed_response = optional(object({
      content_type = string
      message_body = optional(string)
      status_code  = optional(string)
    }))
    forward = optional(object({
      target_groups = list(object({
        target_group_name = string
        weight            = optional(number)
      }))
      stickiness = optional(object({
        enabled  = bool
        duration = number
      }))
    }))
  }))
  default = {}
}

variable "listener_rule_conditions" {
  description = <<-EOF
    Map of listener rule names to condition configurations.
    Example: {
      "api-rule" = [
        {
          path_pattern = {
            values = ["/api/*"]
          }
        }
      ]
    }
  EOF
  type = map(list(object({
    host_header = optional(object({
      values = list(string)
    }))
    http_header = optional(object({
      http_header_name = string
      values           = list(string)
    }))
    http_request_method = optional(object({
      values = list(string)
    }))
    path_pattern = optional(object({
      values = list(string)
    }))
    query_string = optional(list(object({
      key   = optional(string)
      value = string
    })))
    source_ip = optional(object({
      values = list(string)
    }))
  })))
  default = {}
}

variable "listener_rule_tags" {
  description = <<-EOF
    Map of listener rule names to additional tags.
    Example: {
      "api-rule"    = { Service = "api" }
      "static-rule" = { Service = "static" }
    }
  EOF
  type        = map(map(string))
  default     = {}
}

################################################################################
# Common
################################################################################

variable "tags" {
  description = <<-EOF
    Tags to apply to all resources.
    Example: {
      Environment = "dev"
      Project     = "my-project"
      ManagedBy   = "terraform"
    }
  EOF
  type        = map(string)
  default     = {}
}
