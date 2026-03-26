variable "name" {}
variable "env" {}
variable "cluster_role_arn" {}
variable "node_role_arn" {}
variable "subnet_ids" { type = list(string) }
variable "ng_subnet_ids" { type = list(string) }
variable "sg_ids" { type = list (string) }
variable "public_cidrs" { type = list(string) }
variable "cluster_version" { default = "1.33" }

variable "node_groups" {
  type = map(object({
    desired        = number
    max            = number
    min            = number
    instance_types = list(string)
  }))
}
