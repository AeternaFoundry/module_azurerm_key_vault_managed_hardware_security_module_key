variable "key_vault_managed_hardware_security_module_keys" {
  description = <<EOT
Map of key_vault_managed_hardware_security_module_keys, attributes below
Required:
    - key_opts
    - key_type
    - managed_hsm_id
    - name
Optional:
    - curve
    - expiration_date
    - key_size
    - not_before_date
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    key_opts        = set(string)
    key_type        = string
    managed_hsm_id  = string
    name            = string
    curve           = optional(string)
    expiration_date = optional(string)
    key_size        = optional(number)
    not_before_date = optional(string)
    tags            = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.key_vault_managed_hardware_security_module_keys : (
        can(regex("^(/[^/]+/[^/]+)+$", v.managed_hsm_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_managed_hardware_security_module_keys : (
        contains(["EC-HSM", "oct-HSM", "RSA-HSM"], v.key_type)
      )
    ])
    error_message = "must be one of: \"EC-HSM\", \"oct-HSM\", \"RSA-HSM\""
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_managed_hardware_security_module_keys : (
        alltrue([for x in v.key_opts : contains(["decrypt", "encrypt", "sign", "unwrapKey", "verify", "wrapKey", "import"], x)])
      )
    ])
    error_message = "must be one of: \"decrypt\", \"encrypt\", \"sign\", \"unwrapKey\", \"verify\", \"wrapKey\", \"import\""
  }
  validation {
    condition = alltrue([
      for k, v in var.key_vault_managed_hardware_security_module_keys : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

