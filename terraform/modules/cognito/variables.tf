variable "name_prefix" {
  type = string
}

variable "callback_urls" {
  type        = list(string)
  description = "OAuth callback URLs for the app client"
}

variable "logout_urls" {
  type        = list(string)
  description = "OAuth logout URLs for the app client"
  default     = ["http://localhost:3000/"]
}

variable "create_test_user" {
  type        = bool
  description = "Create a dev test user in the user pool"
  default     = true
}

variable "test_user_email" {
  type        = string
  description = "Email attribute for the dev test user"
  default     = "testuser@example.com"
}

variable "test_user_password" {
  type        = string
  description = "Password for the dev test user (meet pool password policy)"
  sensitive   = true
}
