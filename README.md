# Terraform AWS Infrastructure



## 1. About the project

This project was created to practise Infrastructure as Code (IaC) and learn how to manage AWS infrastructure with Terraform.

The goal was to create a basic AWS environment, launch an EC2 instance and run an Nginx web server in a Docker container.

I also worked on AWS access management, including IAM identities, roles, permissions and local AWS CLI profiles.

---

## 2. Technologies

- Terraform
- AWS
- AWS CLI
- IAM
- VPC
- EC2
- Amazon Linux 2023
- AWS Systems Manager (SSM)
- Docker
- Nginx

---

## 3. AWS infrastructure

The Terraform configuration defines:

- VPC and a public subnet
- Internet Gateway
- Public route table and a route to the Internet Gateway
- Security Group
- EC2 instance running Amazon Linux 2023
- IAM role and instance profile for SSM access

The Security Group allows inbound HTTP traffic on port 80 and outbound HTTPS traffic on port 443. It does not allow inbound SSH traffic.

![AWS_infrastructure_managed_with_Terraform](AWS_infrastructure_managed_with_Terraform.svg)

---

## 4. Security and access management

Access management was an important part of this project.

I configured separate AWS CLI profiles to use an IAM user for login and an IAM role for Terraform operations:

- `terraform-operator-login` – login profile for the IAM user `terraform-operator`.
- `terraform-source` – obtains credentials from the login profile.
- `terraform` – assumes the `TerraformInfrastructureRole` IAM role.

This setup helped me understand the difference between an IAM user, an IAM role and the policies that define their permissions.



### AWS CLI profiles

The profiles are configured locally on the machine. The shared configuration is stored in:

```text
~/.aws/config
```

The relevant profile configuration looks like this:

```ini
[profile terraform-source]
credential_process = aws configure export-credentials --profile terraform-operator-login --format process
region = eu-north-1

[profile terraform]
role_arn = arn:aws:iam::<ACCOUNT_ID>:role/TerraformInfrastructureRole
source_profile = terraform-source
role_session_name = terraform-infrastructure
region = eu-north-1
```

Replace `<ACCOUNT_ID>` with the 12-digit AWS account ID.

The login profile was configured separately using:

```bash
aws login --profile terraform-operator-login --region eu-north-1
```

The Terraform AWS provider uses the `terraform` profile:

```hcl
provider "aws" {
  region  = "eu-north-1"
  profile = "terraform"
}
```

To check which AWS identity is active, run:

```bash
aws sts get-caller-identity --profile terraform
```

The local AWS configuration and authentication data should not be committed to the repository.


### EC2 access with Systems Manager

The EC2 instance uses an IAM role and instance profile with the AWS managed policy `AmazonSSMManagedInstanceCore`. This allows the instance to communicate with Systems Manager.

I used Session Manager to connect to the instance without opening SSH access or managing SSH keys.

---

## 5. Docker and Nginx

The `ec2_user_data.sh` script runs when the EC2 instance is launched.

It installs Docker, starts the Docker service, downloads the Nginx image and starts an Nginx container.

I first checked that the default Nginx page was available over HTTP. I then tested a static website from this repository by copying its files to the running container. This copy was done manually and was not part of the Terraform automation.

The screenshot below shows the static website served by the Nginx container.

![Static website served by Nginx](Static_website.png)

---

## 6. Challenges and lessons learned

Some parts of this project required extra time and troubleshooting:

- **IAM and AWS CLI permissions** - configuring the IAM user, understanding roles and policies, and setting up separate AWS CLI profiles.
- **AWS authentication** - understanding how the login profile, source profile and assumed role work together.
- **AWS networking** - learning how the VPC, subnet, Internet Gateway, route table and Security Group work together.
- **Secure EC2 access** - configuring Session Manager access without opening SSH port 22.
- **Terraform workflow** - using init, fmt, validate, plan and destroy, and reviewing execution plans before making infrastructure changes.

---

## 7. Current status

The Terraform configuration was used to create and test the AWS infrastructure.

The test resources managed by this project have been destroyed. No AWS infrastructure from this project is currently running.

The Terraform configuration and website files remain in the repository.
