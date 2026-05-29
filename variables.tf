# Input Variables

# AWS Region
variable "region" {
  description = "Region in which AWS Resource will be created"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "instance type of the EC2 instance"
  type        = string
  default     = "t2.micro"
}

variable "function_name" {
  description = "Name of the Lambda function"
  type        = string
  default     = "my-lambda-function"
}

variable "api_url" {
  description = "API URL to fetch data from"
  type        = string
  default     = "https://api.chucknorris.io/jokes/random"
}