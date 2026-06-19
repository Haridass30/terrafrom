Terraform Installation Guide (Ubuntu/Linux)

This guide covers installing Terraform on Ubuntu and verifying the installation.

1. Update System Packages
sudo apt update
sudo apt upgrade -y

2. Install Required Packages
sudo apt install -y gnupg software-properties-common curl

3. Add HashiCorp GPG Key
wget -O- https://apt.releases.hashicorp.com/gpg | \
gpg --dearmor | \
sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null

Verify the key:

gpg --no-default-keyring \
--keyring /usr/share/keyrings/hashicorp-archive-keyring.gpg \
--fingerprint

4. Add HashiCorp Repository
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
sudo tee /etc/apt/sources.list.d/hashicorp.list

Update package list:
sudo apt update

5. Install Terraform
sudo apt install terraform -y

6. Verify Installation
terraform -version

Example output:

Terraform v1.13.0
on linux_amd64