variable "role_name" {
  type = string
}

variable "assume_role_policy" {
  type = any
}

variable "policy_arns" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
