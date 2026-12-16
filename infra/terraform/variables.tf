variable "location" {
  description = "Azure region u kome pravimo resurse"
  type        = string
  default     = "italynorth"
}

variable "environment" {
  description = "Ime okruzenja, deo je imena svih resursa (vm-dev, nsg-dev...)"
  type        = string
  default     = "dev"
}

# Ako velicina nije dostupna u regionu (greska SkuNotAvailable), probaj npr.
# terraform apply -var="vm_size=Standard_B2ats_v2" (jeftinija) ili promeni location
variable "vm_size" {
  description = "Velicina VM-a (broj CPU-a i kolicina RAM-a)"
  type        = string
  default     = "Standard_E2s_v3"
}

variable "admin_user" {
  description = "Korisnik sa kojim se logujemo na VM"
  type        = string
  default     = "azureuser"
}

# Skripta intro_terraform_vm.sh postavlja ovu promenljivu na nasu javnu IP adresu (TF_VAR_ssh_allowed_ip)
variable "ssh_allowed_ip" {
  description = "Adresa sa koje je dozvoljen SSH, npr. 1.2.3.4/32; * znaci sa bilo koje adrese"
  type        = string
  default     = "*"
}
