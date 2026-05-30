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

variable "db_host" {
  description = "Database host endpoint"
  type        = string
  default     = "the-db-test.cmbgw4uzua4u.us-east-1.rds.amazonaws.com"
}

variable "db_user" {
  description = "Database username"
  type        = string
  default     = "richard"
}

variable "db_password" {
  description = "Database password"
  type        = string
  default     = "sjfsf02392023mlskdf"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "mydb"
}