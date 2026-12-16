output "vm_ip" {
  description = "Javna IP adresa VM-a"
  value       = azurerm_public_ip.main.ip_address
}

output "admin_user" {
  description = "Korisnik sa kojim se logujemo na VM"
  value       = var.admin_user
}

# sensitive = true: terraform output ga ne ispisuje, osim ako ga trazimo po imenu
output "ssh_private_key" {
  description = "Privatni SSH kljuc za pristup VM-u"
  value       = tls_private_key.ssh.private_key_pem
  sensitive   = true
}
