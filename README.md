# terraform-aws-3-tier-architecture
AWS 3-Tier Architecture deployed using Terraform

#Technologies Used
  VPC – Provides an isolated network
  Public Subnet – Hosts internet-facing resources
  Private Subnet – Hosts application resources
  Database Subnet – Used for database resources
  Internet Gateway – Provides internet access to public resources
  NAT Gateway – Allows private resources to access the internet
  Route Tables – Controls network traffic
  Security Groups – Controls inbound and outbound traffic
  EC2 – Application/compute resources
  RDS – Database layer

  #Project Structure
   aws-3-tier-terraform/
aws-3-tier-terraform/
│
├── main.tf
├── output.tf
├── variable.tf
├── .terraform.lock.hcl
├── README.md
└── .gitignore

#Terraform Deployment
  step 1: Open Terminal
          Go to your terraform project folder with command cd and your project name
          check your files with command ls
  step 2: If AWS CLI is not configured then configured with commands
           aws configure
  step 3: Initialize Terraform with command
          terraform init
  step 4: Create terraform plan with command
          terraform plan
  step 5: Deploy the infrastructure with command
          terraform apply --auto-approve
  step 6: After deployment check
           terraform output
  step 7: Verify in aws console         
