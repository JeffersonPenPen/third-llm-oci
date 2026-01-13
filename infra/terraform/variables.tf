variable "tenancy_ocid" {
  description = "OCI tenancy OCID"
  type        = string
}

variable "user_ocid" {
  description = "OCI user OCID"
  type        = string
}

variable "fingerprint" {
  description = "API key fingerprint"
  type        = string
}

variable "private_key_path" {
  description = "Path to the OCI API private key (.pem)"
  type        = string
}

variable "region" {
  description = "OCI region (e.g., sa-saopaulo-1)"
  type        = string
}

variable "compartment_ocid" {
  description = "Target compartment OCID"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key to access the instance"
  type        = string
}

variable "project_name" {
  description = "Name prefix for resources"
  type        = string
  default     = "ai-judge"
}

variable "vcn_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type    = string
  default = "10.0.10.0/24"
}

variable "instance_shape" {
  description = "Compute shape (e.g., VM.Standard.E4.Flex)"
  type        = string
  default     = "VM.Standard.E4.Flex"
}

variable "ocpus" {
  description = "Flex shape OCPUs (if applicable)"
  type        = number
  default     = 1
}

variable "memory_in_gbs" {
  description = "Flex shape memory (if applicable)"
  type        = number
  default     = 8
}

variable "os_name" {
  description = "Image OS (Oracle Linux recommended)"
  type        = string
  default     = "Oracle Linux"
}

variable "os_version" {
  description = "Image OS version (e.g., 9)"
  type        = string
  default     = "9"
}

# --- bootstrap placeholders (safe for Git) ---

variable "git_repo_url" {
  description = "Git repo to clone on the instance (placeholder in Git)"
  type        = string
  default     = "https://github.com/SEU_USUARIO/third-llm-oci.git"
}

variable "git_branch" {
  description = "Branch/tag to checkout"
  type        = string
  default     = "main"
}

variable "llm_model_id" {
  description = "Model id to pull on Ollama (placeholder)"
  type        = string
  default     = "qwen2.5:14b"
}
