variable "name" {
  description = "Prefix for the autoscaling group"
  type        = string
  default     = null
}

variable "region" {
  description = "Name of the AWS Region"
  type        = string
}

variable "env" {
  description = "Environment of the Tailscale instances"
  default     = ""
  type        = string
}

variable "ami_filter" {
  description = "Map of lists used to create the AMI filter for the Tailscale instances AMI."
  type        = map(list(string))

  default = {
    name = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

variable "ami_owner" {
  description = "Owner ID of the AMI"
  type        = string

  default = "099720109477" # AWS account ID of Canonical
}

variable "vpc_id" {
  description = "ID of the VPC where the Tailscale instances will be created"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs where the Tailscale instances will be created"
  type        = list(string)
}

variable "advertise_routes" {
  description = "List of CIDR blocks that are routed through Tailscale"
  type        = list(string)

  validation {
    condition     = alltrue([for route in var.advertise_routes : can(cidrhost(route, 0))])
    error_message = "advertise_routes must be a list of valid CIDR blocks."
  }
}

variable "auth_key" {
  type        = string
  description = "Tailscale auth key used to join the tailnet"
  sensitive   = true
  default     = ""
}

variable "tailscale_version" {
  type        = string
  description = "Tailscale version to install. Latest version is used if not set."
  default     = ""
}

variable "tailscale_ssh_enabled" {
  type        = bool
  description = "If true Tailscale will be started with SSH support"
  default     = false
}

variable "extra_args" {
  type        = string
  description = "Additional arguments to append to the tailscale command line"
  default     = ""
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3a.micro"
}

variable "root_volume_type" {
  description = "EBS volume type of the instances root volume (e.g. gp3, gp2). Types requiring provisioned IOPS (io1, io2) are not supported as no IOPS setting is exposed."
  type        = string
  default     = "gp3"
}

variable "autoscaling" {
  description = "Autoscaling configuration"
  type = object({
    min = number
    max = number
  })
  default = {
    min = 1
    max = 2
  }

  validation {
    condition     = var.autoscaling.min >= 1 && var.autoscaling.min <= var.autoscaling.max
    error_message = "autoscaling.min must be greater than or equal to 1 and less than or equal to autoscaling.max."
  }
}

variable "prometheus_node_exporter_enabled" {
  description = "If set to true install and start a prometheus node exporter"
  type        = bool
  default     = false
}

variable "ssm_enabled" {
  description = "If set to true install and start the AWS SSM agent"
  type        = bool
  default     = false
}

variable "resources_to_tag" {
  type        = list(string)
  default     = ["instance", "volume"]
  description = "list of resources we want to tag on aws_launch_template"
}

variable "tags" {
  description = "Default tags for all the resources"
  type        = map(string)
  default     = {}
}
