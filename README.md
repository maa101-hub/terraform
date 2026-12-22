# 🏗️ Terraform — Day 01

> **Infrastructure as Code | Fundamentals | Hands-on Practice**

![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA?logo=terraform&logoColor=white)
![Linux](https://img.shields.io/badge/Platform-Ubuntu-E95420?logo=ubuntu&logoColor=white)
![AWS](https://img.shields.io/badge/Cloud-AWS-232F3E)

## 📑 Table of Contents

1. [Introduction and history](#01--introduction-and-history)
2. [Why Terraform?](#02--why-terraform)
3. [Terraform vs Ansible](#03--terraform-vs-ansible)
4. [Installation](#04--installation)
5. [GPG key](#05--gpg-key)
6. [HCL and blocks](#06--hcl-and-blocks)
7. [Resources](#07--resources)
8. [Variables](#08--variables)
9. [Outputs](#09--outputs)
10. [Workflow](#10--workflow)
11. [State and GitHub](#11--state-and-github)
12. [Quick revision](#12--quick-revision)

---

## 01 · Introduction and History

**Terraform** is an Infrastructure as Code (IaC) tool developed by HashiCorp to provision, update and manage infrastructure using declarative configuration files.

| Property | Details |
| :--- | :--- |
| Developer | HashiCorp |
| Initial release | July 2014 |
| Implementation language | Go |
| Configuration language | HCL |
| Approach | Declarative |
| File extension | `.tf` |

<details>
<summary><b>History of Terraform</b></summary>

- **2012:** HashiCorp was founded.
- **2014:** Terraform was introduced.
- **2021:** Terraform 1.0 was released.
- **2023:** Terraform changed its license from MPL 2.0 to BSL 1.1.
- **2025:** IBM completed its acquisition of HashiCorp.

</details>

## 02 · Why Terraform?

Before IaC, engineers often created servers, networks and databases manually through cloud consoles.

| Manual provisioning problem | Terraform solution |
| :--- | :--- |
| Repetitive work | Reusable configuration |
| Human errors | Reviewed, consistent code |
| Difficult scaling | Automated provisioning |
| Inconsistent environments | Shared configuration |
| Difficult change tracking | Git version control |
| Unexpected changes | Execution plan before applying |

```mermaid
flowchart LR
    A[Engineer] --> B[HCL configuration]
    B --> C[Terraform]
    C --> D[AWS]
    C --> E[Azure]
    C --> F[Google Cloud]
```

> [!NOTE]
> **Infrastructure as Code:** Managing infrastructure using configuration files rather than manual operations. Declarative IaC describes **what** is required; imperative automation describes **how** to achieve it.

## 03 · Terraform vs Ansible

| Feature | Terraform | Ansible |
| :--- | :--- | :--- |
| Primary purpose | Infrastructure provisioning | Configuration management |
| Language | HCL | YAML |
| Execution | Desired-state planning | Ordered tasks |
| State | Maintains Terraform state | No equivalent central state |
| Communication | Provider APIs | SSH, WinRM, APIs |
| Architecture | Agentless | Agentless |
| Example | Create EC2 | Install Docker on EC2 |

```mermaid
flowchart LR
    A[Terraform] -->|Provisions| B[EC2 instance]
    B --> C[Ansible]
    C -->|Configures| D[Docker / Java / Nginx]
```

Both tools can provision infrastructure, but their primary strengths differ.

## 04 · Installation

<details open>
<summary><b>Ubuntu / Linux installation commands</b></summary>

### Step 1 — Install dependencies

```bash
sudo apt-get update
sudo apt-get install -y gnupg software-properties-common wget
```

### Step 2 — Add HashiCorp public GPG key

```bash
wget -O- https://apt.releases.hashicorp.com/gpg | \
  gpg --dearmor | \
  sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
```

### Step 3 — Add repository

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo "$VERSION_CODENAME") main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
```

### Step 4 — Install and verify

```bash
sudo apt-get update
sudo apt-get install terraform
terraform -version
```

</details>

[Official installation documentation](https://developer.hashicorp.com/terraform/install)

## 05 · GPG Key

**GNU Privacy Guard (GPG)** is a cryptographic tool used for encryption and digital signatures. During installation, APT uses the trusted public key to verify signed repository metadata and validates packages against that metadata.

```mermaid
flowchart TD
    A[HashiCorp signs repository metadata] --> B[APT downloads metadata]
    B --> C[Verify using trusted public key]
    C --> D{Valid signature?}
    D -->|Yes| E[Validate and install packages]
    D -->|No| F[Reject untrusted metadata]
```

## 06 · HCL and Blocks

**HashiCorp Configuration Language (HCL)** is a human-readable language for describing configurations using blocks, arguments and expressions.

```hcl
block_type "label1" "label2" {
  argument = value
}
```

| Block | Purpose |
| :--- | :--- |
| `terraform` | Terraform and provider requirements |
| `provider` | Configure external services |
| `resource` | Manage infrastructure |
| `variable` | Declare input values |
| `output` | Expose values |
| `data` | Read existing information |
| `locals` | Define local expressions |
| `module` | Reuse configurations |

**`providers.tf`**

```hcl
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }
}

provider "aws" {
  region = var.region
}
```

## 07 · Resources

A resource represents an infrastructure object managed by Terraform, such as an EC2 instance, VPC or S3 bucket.

**`main.tf`**

```hcl
resource "aws_instance" "my_server" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name = "Terraform-Server"
  }
}
```

- `resource` — Block type
- `aws_instance` — Resource type
- `my_server` — Local resource name
- `ami` — Argument
- `var.ami_id` — Expression referencing an input variable

Resource reference: `aws_instance.my_server.id`

## 08 · Variables

Input variables make configurations flexible and reusable without hardcoding values.

**`variables.tf`**

```hcl
variable "region" {
  type    = string
  default = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Valid AMI ID in the selected region"
  type        = string
}
```

<details>
<summary><b>Variable types and input methods</b></summary>

| Type | Meaning |
| :--- | :--- |
| `string` | Text |
| `number` | Numeric value |
| `bool` | True or false |
| `list` | Ordered collection |
| `map` | Key-value collection |
| `set` | Unique values |
| `object` | Named attributes |
| `tuple` | Fixed element types |

**Using `terraform.tfvars`:**

```hcl
instance_type = "t3.micro"
```

**Using CLI:**

```bash
terraform plan -var="instance_type=t3.micro"
```

**Using environment variables:**

```bash
export TF_VAR_instance_type="t3.micro"
```

</details>

## 09 · Outputs

Outputs expose useful information from Terraform-managed infrastructure.

**`outputs.tf`**

```hcl
output "instance_id" {
  value = aws_instance.my_server.id
}

output "public_ip" {
  value = aws_instance.my_server.public_ip
}
```

```bash
terraform output
terraform output public_ip
terraform output -json
```

## 10 · Workflow

```mermaid
flowchart TD
    A[Write configuration] --> B[terraform init]
    B --> C[terraform fmt]
    C --> D[terraform validate]
    D --> E[terraform plan]
    E --> F{Review changes}
    F -->|Approved| G[terraform apply]
    F -->|Changes needed| A
    G --> H[Managed infrastructure]
    H -->|When no longer needed| I[terraform destroy]
```

| Command | Purpose |
| :--- | :--- |
| `terraform init` | Initialize providers, modules and backend |
| `terraform fmt` | Format HCL |
| `terraform validate` | Check configuration consistency |
| `terraform plan` | Preview changes |
| `terraform apply` | Apply approved changes |
| `terraform destroy` | Remove managed resources |

Plan symbols: `+` create, `-` delete, `~` update, `-/+` replace.

> [!WARNING]
> Before applying the AWS example, configure AWS authentication, supply a valid regional AMI ID and check costs. Review the plan before approving it. Destroy resources when no longer needed.

## 11 · State and GitHub

Terraform state maps configuration resources to real infrastructure and records their attributes.

```text
 day-01/
 ├── README.md
 ├── providers.tf
 ├── main.tf
 ├── variables.tf
 ├── outputs.tf
 ├── .terraform.lock.hcl
 └── .gitignore
```

**`.gitignore`**

```gitignore
**/.terraform/*
*.tfstate
*.tfstate.*
*.tfvars
*.tfvars.json
*.tfplan
tfplan
.env
*.pem
crash.log
```

> [!IMPORTANT]
> Never commit state files or credentials to a public repository. Commit `.terraform.lock.hcl` to preserve provider selections.

## 12 · Quick Revision

<details>
<summary><b>What is Terraform?</b></summary>

A declarative IaC tool for provisioning and managing infrastructure.
</details>
<details>
<summary><b>Why is Terraform different from Ansible?</b></summary>

Terraform primarily provisions infrastructure; Ansible primarily configures systems and applications.
</details>
<details>
<summary><b>What is the difference between plan and apply?</b></summary>

Plan previews proposed changes. Apply executes changes.
</details>
<details>
<summary><b>Why is a GPG key used?</b></summary>

To verify the authenticity and integrity of signed repository metadata.
</details>
<details>
<summary><b>What is Terraform state?</b></summary>

A record mapping Terraform resource addresses to real infrastructure objects and their attributes.
</details>

---

## ✅ Day 01 — Learning Checklist

- [x] Terraform introduction and history
- [x] Infrastructure as Code and manual provisioning problems
- [x] Terraform vs Ansible
- [x] Installation and GPG key
- [x] HCL and blocks
- [x] Resources, variables and outputs
- [x] Terraform workflow

**Additional revision:** State management and safe GitHub project structure.
