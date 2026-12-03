variable "location" {
  type    = string
  default = "australiaeast"
}
variable "environments" {
  type = map(string)
  default = {
    "dev"  = "Standard_D2plds_v6"
    "qa"   = "Standard_D2pls_v6"
    "prod" = "Standard_D2plds_v6"
  }
}
variable "adminusername" {
  type    = string
  default = "devopsuser"
}
variable "ssh_publickey_path" {
  type    = string
  default = "c:/Users/ADMIN/.ssh/devopsuser_key.pub"
}

#ssh-keygen -t rsa -b 4096 -C "devopsuser" -f "$HOME\.ssh\devopsuser_key"
#Generating public/private rsa key pair.
#Enter passphrase (empty for no passphrase): 
#Enter same passphrase again: 
#c:\Users\ADMIN\.ssh\devopsuser_key.pub
