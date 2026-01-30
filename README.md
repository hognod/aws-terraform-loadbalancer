# terraform-aws-loadbalancer

AWS Load Balancer를 생성하고 관리하는 Terraform 모듈입니다.

## 포함된 리소스

- Load Balancer (Application / Network / Gateway)
- Target Groups
- Listeners
- Listener Rules (ALB only)

## 사용법

### ALB 기본 사용 예시

```hcl
module "alb" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-loadbalancer.git"

  name               = "my-alb"
  load_balancer_type = "application"
  internal           = false

  subnets         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_groups = ["sg-0123456789abcdef0"]

  # Target Groups
  target_group_names     = ["web-tg"]
  target_group_ports     = [80]
  target_group_protocols = ["HTTP"]
  target_group_vpc_id    = "vpc-0123456789abcdef0"

  target_group_health_checks = {
    "web-tg" = {
      path     = "/health"
      protocol = "HTTP"
      matcher  = "200-299"
    }
  }

  # Listeners
  listener_names     = ["http"]
  listener_ports     = [80]
  listener_protocols = ["HTTP"]

  listener_default_actions = {
    "http" = {
      type              = "forward"
      target_group_name = "web-tg"
    }
  }

  tags = {
    Environment = "dev"
    Project     = "my-project"
  }
}
```

### ALB with HTTPS 설정 예시

```hcl
module "alb" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-loadbalancer.git"

  name               = "my-alb"
  load_balancer_type = "application"
  internal           = false

  subnets         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_groups = ["sg-0123456789abcdef0"]

  # Target Groups
  target_group_names     = ["web-tg"]
  target_group_ports     = [80]
  target_group_protocols = ["HTTP"]
  target_group_vpc_id    = "vpc-0123456789abcdef0"

  target_group_health_checks = {
    "web-tg" = {
      path     = "/health"
      protocol = "HTTP"
      matcher  = "200-299"
    }
  }

  # Listeners
  listener_names            = ["http", "https"]
  listener_ports            = [80, 443]
  listener_protocols        = ["HTTP", "HTTPS"]
  listener_ssl_policies     = ["", "ELBSecurityPolicy-TLS13-1-2-2021-06"]
  listener_certificate_arns = ["", "arn:aws:acm:ap-northeast-2:123456789012:certificate/12345678-1234-1234-1234-123456789012"]

  listener_default_actions = {
    "http" = {
      type = "redirect"
      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }
    "https" = {
      type              = "forward"
      target_group_name = "web-tg"
    }
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

### ALB with Listener Rules 설정 예시

```hcl
module "alb" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-loadbalancer.git"

  name               = "my-alb"
  load_balancer_type = "application"
  internal           = false

  subnets         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_groups = ["sg-0123456789abcdef0"]

  # Target Groups
  target_group_names     = ["web-tg", "api-tg"]
  target_group_ports     = [80, 8080]
  target_group_protocols = ["HTTP", "HTTP"]
  target_group_vpc_id    = "vpc-0123456789abcdef0"

  target_group_health_checks = {
    "web-tg" = {
      path = "/health"
    }
    "api-tg" = {
      path = "/api/health"
    }
  }

  # Listeners
  listener_names            = ["https"]
  listener_ports            = [443]
  listener_protocols        = ["HTTPS"]
  listener_ssl_policies     = ["ELBSecurityPolicy-TLS13-1-2-2021-06"]
  listener_certificate_arns = ["arn:aws:acm:ap-northeast-2:123456789012:certificate/12345678-1234-1234-1234-123456789012"]

  listener_default_actions = {
    "https" = {
      type              = "forward"
      target_group_name = "web-tg"
    }
  }

  # Listener Rules
  listener_rule_names          = ["api-rule"]
  listener_rule_listener_names = ["https"]
  listener_rule_priorities     = [100]

  listener_rule_actions = {
    "api-rule" = {
      type              = "forward"
      target_group_name = "api-tg"
    }
  }

  listener_rule_conditions = {
    "api-rule" = [
      {
        path_pattern = {
          values = ["/api/*"]
        }
      }
    ]
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

### NLB 설정 예시

```hcl
module "nlb" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-loadbalancer.git"

  name               = "my-nlb"
  load_balancer_type = "network"
  internal           = true

  subnets = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]

  enable_cross_zone_load_balancing = true

  # Target Groups
  target_group_names     = ["tcp-tg"]
  target_group_ports     = [443]
  target_group_protocols = ["TCP"]
  target_group_vpc_id    = "vpc-0123456789abcdef0"

  target_group_health_checks = {
    "tcp-tg" = {
      protocol = "TCP"
    }
  }

  # Listeners
  listener_names     = ["tcp"]
  listener_ports     = [443]
  listener_protocols = ["TCP"]

  listener_default_actions = {
    "tcp" = {
      type              = "forward"
      target_group_name = "tcp-tg"
    }
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

### Weighted Target Groups 설정 예시

```hcl
module "alb" {
  source = "git::http://gitlab.mas-cloud.io/terraform/terraform-aws-loadbalancer.git"

  name               = "my-alb"
  load_balancer_type = "application"
  internal           = false

  subnets         = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  security_groups = ["sg-0123456789abcdef0"]

  # Target Groups
  target_group_names     = ["blue-tg", "green-tg"]
  target_group_ports     = [80, 80]
  target_group_protocols = ["HTTP", "HTTP"]
  target_group_vpc_id    = "vpc-0123456789abcdef0"

  # Listeners with weighted forward
  listener_names     = ["http"]
  listener_ports     = [80]
  listener_protocols = ["HTTP"]

  listener_default_actions = {
    "http" = {
      type = "forward"
      forward = {
        target_groups = [
          {
            target_group_name = "blue-tg"
            weight            = 80
          },
          {
            target_group_name = "green-tg"
            weight            = 20
          }
        ]
        stickiness = {
          enabled  = true
          duration = 3600
        }
      }
    }
  }

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

### Load Balancer

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| name | Load Balancer 이름 | `string` | - | yes |
| load_balancer_type | Load Balancer 타입 (application, network, gateway) | `string` | `"application"` | no |
| internal | 내부 Load Balancer 여부 | `bool` | `false` | no |
| security_groups | Security Group ID 목록 (ALB only) | `list(string)` | `[]` | no |
| subnets | Subnet ID 목록 | `list(string)` | `[]` | no |
| enable_deletion_protection | 삭제 보호 활성화 여부 | `bool` | `false` | no |
| enable_cross_zone_load_balancing | Cross-zone 로드 밸런싱 활성화 (NLB/GWLB) | `bool` | `true` | no |
| enable_http2 | HTTP/2 활성화 (ALB only) | `bool` | `true` | no |
| enable_waf_fail_open | WAF fail open 활성화 (ALB only) | `bool` | `false` | no |
| idle_timeout | 유휴 타임아웃 (ALB only) | `number` | `60` | no |
| ip_address_type | IP 주소 타입 (ipv4, dualstack, dualstack-without-public-ipv4) | `string` | `"ipv4"` | no |
| desync_mitigation_mode | Desync 완화 모드 (ALB only) | `string` | `"defensive"` | no |
| drop_invalid_header_fields | 잘못된 헤더 필드 삭제 (ALB only) | `bool` | `false` | no |
| preserve_host_header | Host 헤더 보존 (ALB only) | `bool` | `false` | no |
| enable_xff_client_port | X-Forwarded-For 클라이언트 포트 활성화 (ALB only) | `bool` | `false` | no |
| xff_header_processing_mode | X-Forwarded-For 헤더 처리 모드 (ALB only) | `string` | `"append"` | no |
| enforce_security_group_inbound_rules_on_private_link_traffic | PrivateLink 트래픽에 보안 그룹 인바운드 규칙 적용 (ALB/NLB) | `string` | `null` | no |
| client_keep_alive | 클라이언트 keep alive 시간 (ALB only) | `number` | `3600` | no |
| dns_record_client_routing_policy | DNS 레코드 클라이언트 라우팅 정책 (NLB only) | `string` | `null` | no |
| access_logs | Access logs 설정 | `object` | `{}` | no |
| connection_logs | Connection logs 설정 (ALB only) | `object` | `{}` | no |
| subnet_mappings | Subnet mapping 설정 | `list(object)` | `[]` | no |

### Target Groups

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| target_group_names | Target Group 이름 목록 | `list(string)` | `[]` | no |
| target_group_ports | Target Group 포트 목록 | `list(number)` | `[]` | no |
| target_group_protocols | Target Group 프로토콜 목록 | `list(string)` | `[]` | no |
| target_group_protocol_versions | Target Group 프로토콜 버전 목록 (ALB only) | `list(string)` | `[]` | no |
| target_group_vpc_id | Target Group VPC ID | `string` | `null` | no |
| target_group_target_types | Target Group 타겟 타입 목록 | `list(string)` | `[]` | no |
| target_group_deregistration_delays | Target Group 등록 해제 지연 시간 목록 | `list(number)` | `[]` | no |
| target_group_slow_starts | Target Group slow start 시간 목록 (ALB only) | `list(number)` | `[]` | no |
| target_group_load_balancing_algorithm_types | 로드 밸런싱 알고리즘 타입 목록 (ALB only) | `list(string)` | `[]` | no |
| target_group_load_balancing_cross_zone_enabled | Cross-zone 로드 밸런싱 활성화 목록 (NLB only) | `list(string)` | `[]` | no |
| target_group_load_balancing_anomaly_mitigations | Anomaly mitigation 활성화 목록 (ALB only) | `list(string)` | `[]` | no |
| target_group_ip_address_types | IP 주소 타입 목록 | `list(string)` | `[]` | no |
| target_group_proxy_protocol_v2s | Proxy Protocol v2 활성화 목록 (NLB only) | `list(bool)` | `[]` | no |
| target_group_connection_terminations | Connection termination 활성화 목록 (NLB only) | `list(bool)` | `[]` | no |
| target_group_preserve_client_ips | Preserve client IP 활성화 목록 (NLB only) | `list(bool)` | `[]` | no |
| target_group_lambda_multi_value_headers_enabled | Lambda multi value headers 활성화 목록 | `list(bool)` | `[]` | no |
| target_group_health_checks | Target Group별 Health Check 설정 | `map(object)` | `{}` | no |
| target_group_stickiness | Target Group별 Stickiness 설정 | `map(object)` | `{}` | no |
| target_group_tags | Target Group별 추가 태그 | `map(map(string))` | `{}` | no |

### Listeners

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| listener_names | Listener 이름 목록 | `list(string)` | `[]` | no |
| listener_ports | Listener 포트 목록 | `list(number)` | `[]` | no |
| listener_protocols | Listener 프로토콜 목록 | `list(string)` | `[]` | no |
| listener_ssl_policies | Listener SSL 정책 목록 (HTTPS/TLS only) | `list(string)` | `[]` | no |
| listener_certificate_arns | Listener 인증서 ARN 목록 (HTTPS/TLS only) | `list(string)` | `[]` | no |
| listener_alpn_policies | Listener ALPN 정책 목록 (TLS only) | `list(string)` | `[]` | no |
| listener_default_actions | Listener별 기본 액션 설정 | `map(object)` | `{}` | no |
| listener_tags | Listener별 추가 태그 | `map(map(string))` | `{}` | no |

### Listener Rules

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| listener_rule_names | Listener Rule 이름 목록 | `list(string)` | `[]` | no |
| listener_rule_listener_names | 각 Rule이 속할 Listener 이름 목록 | `list(string)` | `[]` | no |
| listener_rule_priorities | Listener Rule 우선순위 목록 | `list(number)` | `[]` | no |
| listener_rule_actions | Listener Rule별 액션 설정 | `map(object)` | `{}` | no |
| listener_rule_conditions | Listener Rule별 조건 설정 | `map(list(object))` | `{}` | no |
| listener_rule_tags | Listener Rule별 추가 태그 | `map(map(string))` | `{}` | no |

### Common

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| tags | 모든 리소스에 적용할 태그 | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| lb_id | Load Balancer ID |
| lb_arn | Load Balancer ARN |
| lb_arn_suffix | Load Balancer ARN suffix |
| lb_dns_name | Load Balancer DNS name |
| lb_zone_id | Load Balancer Zone ID |
| target_group_ids | Target Group 이름별 ID 맵 |
| target_group_arns | Target Group 이름별 ARN 맵 |
| target_group_arn_suffixes | Target Group 이름별 ARN suffix 맵 |
| target_group_names | Target Group 이름별 실제 이름 맵 |
| listener_ids | Listener 이름별 ID 맵 |
| listener_arns | Listener 이름별 ARN 맵 |
| listener_rule_ids | Listener Rule 이름별 ID 맵 |
| listener_rule_arns | Listener Rule 이름별 ARN 맵 |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0.0 |
| aws | >= 5.0.0 |
