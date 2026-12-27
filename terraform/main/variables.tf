variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "public_key" {
  description = "Public SSH key"
  type        = string
}

variable "alert_email" {
  description = "Email for receiving alerts"
  type        = string
}

variable "admin_cidr" {
  description = "Your public IP in CIDR form, for the monitoring ports"
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && var.admin_cidr != "0.0.0.0/0"
    error_message = "Set admin_cidr to your own address, for example 203.0.113.10/32."
  }
}
