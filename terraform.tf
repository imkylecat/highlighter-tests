# comment
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

/*
  big comment
*/
variable "names" {
  type    = list(string)
  default = ["one", "two"]
}

locals {
  count   = 1 + 2
  enabled = true
  upper   = { for name in var.names : name => upper(name) if name != null }
}

resource "aws_instance" "web" {
  for_each = local.upper
  ami      = data.aws_ami.ubuntu.id

  dynamic "ebs_block_device" {
    for_each = var.names
    content {
      device_name = ebs_block_device.value
    }
  }

  user_data = <<-EOT
    #!/bin/sh
    echo "Hello ${each.value}"
  EOT

  lifecycle {
    ignore_changes = [tags]
  }
}

output "ids" {
  value = "%{for web in aws_instance.web}${web.id}\n%{endfor}"
}
