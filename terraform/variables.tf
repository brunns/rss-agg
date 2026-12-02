variable "feeds_service" {
  description = "Feeds service implementation: `FileFeedsService` or `S3FeedsService`"
  type        = string
  default     = "FileFeedsService"
}

variable "feeds_file" {
  description = "Path to the feeds list file (used by `FileFeedsService`)"
  type        = string
  default     = "feeds.txt"
}

variable "feeds_bucket_name" {
  description = "S3 bucket name containing the feeds list"
  type        = string
  default     = "brunns-rss-agg-feeds"
}

variable "feeds_object_name" {
  description = "S3 object key for the feeds list"
  type        = string
  default     = "feeds.txt"
}

variable "max_items" {
  description = "Maximum number of items in the output feed"
  type        = number
  default     = 50
}

variable "max_connections" {
  description = "Maximum number of concurrent HTTP connections"
  type        = number
  default     = 16
}

variable "max_keepalive_connections" {
  description = "Maximum number of keep-alive HTTP connections"
  type        = number
  default     = 16
}

variable "keepalive_expiry" {
  description = "Keep-alive connection expiry in seconds"
  type        = number
  default     = 5
}

variable "retries" {
  description = "Number of HTTP retry attempts per feed"
  type        = number
  default     = 3
}

variable "fetch_timeout" {
  description = "HTTP request timeout in seconds"
  type        = number
  default     = 3
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 15
}

variable "memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 512
}

variable "log_level" {
  description = "Log verbosity: `ERROR`, `WARNING`, `INFO`, or `DEBUG`"
  type        = string
  default     = "INFO"
}
