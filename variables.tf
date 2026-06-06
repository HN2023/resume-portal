variable "region" {
  description = "AWS region"
  default     = "us-east -1"
}
variable "tags" {
  description = "tags for all resouces"
  default = {
    Environment = "dev"
    Project     = "resume-portal"

  }
}
variable "account_id" {
  description = "AWS Account ID"
  default     = 533267394073
}