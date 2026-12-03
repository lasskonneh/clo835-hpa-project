variable "region" {
  description = "AWS Learner Lab region"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Lab-permitted x86_64 EC2 instance type with enough resources for kind"
  type        = string
  default     = "m5.large"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair in the selected region"
  type        = string
}

variable "ssh_cidr" {
  description = "Your public IPv4 address with /32, such as 203.0.113.10/32"
  type        = string

  validation {
    condition     = can(cidrhost(var.ssh_cidr, 0)) && can(regex("^[0-9.]+/32$", var.ssh_cidr))
    error_message = "Enter one valid IPv4 address with a /32 suffix."
  }
}

variable "project_url" {
  description = "HTTPS URL of the public GitHub repository to deploy"
  type        = string
  default     = "https://github.com/lasskonneh/clo835-hpa-project.git"

  validation {
    condition     = can(regex("^https://github[.]com/[A-Za-z0-9._-]+/[A-Za-z0-9._-]+([.]git)?$", var.project_url))
    error_message = "Use an HTTPS GitHub repository URL without credentials."
  }
}

variable "project_commit" {
  description = "Full 40-character commit SHA already pushed to the public repository"
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{40}$", var.project_commit))
    error_message = "Use the full 40-character lowercase Git commit SHA."
  }
}

variable "lab_instance_profile" {
  description = "Optional existing Learner Lab instance profile, if the lab requires one"
  type        = string
  default     = null
}
