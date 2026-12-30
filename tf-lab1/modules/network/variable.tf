variable "prefix" {type = string }
variable "location" { type = string }
variable "address_space" { type = list(string) }
variable "subnets" {type = map(string) }

