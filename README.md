# End-to-End DevSecOps & AWS Platform Security Pipeline

[![Shift-Left Security Gate](https://github.com/SatyamSinhaic060/platform-security-lab/actions/workflows/security-gate.yml/badge.svg)](https://github.com/SatyamSinhaic060/platform-security-lab/actions/workflows/security-gate.yml)

A shift-left to runtime security pipeline demonstrating automated secret detection, Static Application Security Testing (SAST), Infrastructure-as-Code (IaC) policy enforcement, least-privilege IAM deployment on AWS (`ap-southeast-2`), zero-SSH server access, and live Cloud Security Posture Management (CSPM) auditing.

---

## Architecture & Defense-in-Depth Flow

```text
[Developer Workstation (WSL2)]
   │  1. Pre-Commit Hooks: Gitleaks (Secrets) + Semgrep (SAST) + Checkov (IaC)
   ▼
[GitHub Actions CI Gate]
   │  2. Automated PR/Push Validation: Gitleaks + Semgrep + Terraform Validate + Checkov
   ▼
[Hardened Terraform Provisioning (ap-southeast-2)]
   │  3. Resource-Scoped IAM Policy + IMDSv2 Enforced + Encrypted EBS + Zero-Ingress SG
   ▼
[Runtime Access & Live CSPM Audit]
      4. AWS SSM Session Manager (Zero-SSH) + Powerpipe / Steampipe Foundational Security Checks
```

---

## Repository Structure

```text
.
├── .github/
│   └── workflows/
│       └── security-gate.yml               # CI pipeline: Gitleaks, Semgrep, Checkov & Terraform validate
├── .pre-commit-config.yaml                 # Local shift-left security hooks
├── .gitignore                              # Excludes .terraform/, *.tfstate*, and .env
├── .terraform.lock.hcl                     # Pinned Terraform provider checksums
├── Makefile                                # Automation shortcuts for local scanning & Terraform
├── app.py                                  # Python target for Semgrep SAST & Gitleaks validation
├── main.tf                                 # Hardened AWS EC2 & Security Group Terraform blueprint
├── policies/
│   └── terraform-ec2-lab-policy.json       # Least-privilege IAM policy with scoped PassRole & SSM
├── docs/
│   └── evidence/                           # Scan logs and Powerpipe compliance outputs
└── README.md
```

---

## Security Controls Matrix

| Risk / Attack Vector | Preventive Control (Shift-Left) | Runtime & Detective Control (Cloud) |
| :--- | :--- | :--- |
| **Hardcoded Secrets / Credentials** | Gitleaks pre-commit hook & CI gate | `.gitignore` blocks `.tfstate` and `.env` commits |
| **Application Code Vulnerabilities** | Semgrep SAST ruleset on `app.py` | CI gate blocks merges on high-severity findings |
| **SSRF & Metadata Credential Theft** | Checkov IaC scan (`CKV_AWS_79`) | IMDSv2 enforced (`http_tokens = "required"`), verified via Powerpipe `EC2.8` |
| **SSH Brute-Force / Exposed Ports** | Checkov SG scan (`CKV_AWS_24`) | Zero inbound SG rules; shell access via AWS SSM Session Manager (`443` egress) |
| **Unencrypted Data at Rest** | Checkov EBS scan (`CKV_AWS_8`) | Root EBS volume encrypted (`encrypted = true`), verified via Powerpipe `EC2.3` |
| **IAM Privilege Escalation** | Resource-scoped IAM policy JSON | `iam:PassRole` and `ssm:StartSession` restricted to explicit role/document ARNs |

---

## Quickstart

### 1. Local Shift-Left Security Gates
```bash
pre-commit install
pre-commit run --all-files
checkov -f main.tf
```

### 2. Provision Hardened AWS Infrastructure
```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

### 3. Zero-SSH Runtime Access (AWS SSM Session Manager)
```bash
aws ssm start-session --target <INSTANCE_ID>
```

### 4. Live CSPM Compliance Audit (Powerpipe + Steampipe)
```bash
steampipe service start
powerpipe benchmark run aws_compliance.benchmark.foundational_security_ec2
steampipe service stop
```

### 5. Clean Up Lab Resources (Zero-Cost Teardown)
```bash
terraform destroy
```

---

## Live Verification Summary (AWS `ap-southeast-2`)

Running `aws_compliance.benchmark.foundational_security_ec2` via Powerpipe against the deployed infrastructure confirmed that all provisioned controls passed:

* **`EC2.3` (`OK`):** Attached root EBS volume encrypted at rest (`encrypted = true`).
* **`EC2.8` (`OK` — `HIGH`):** Instance Metadata Service Version 2 (`IMDSv2`) strictly enforced (`http_tokens = "required"`).
* **`EC2.18` & `EC2.19` (`OK` — `HIGH`):** Custom security group enforces zero unrestricted inbound rules.
* **`EC2.17`, `EC2.24`, `EC2.180` (`OK`):** Single ENI, HVM virtualization, and source/destination checking enabled.

---

## Architectural Trade-Offs & Design Decisions

* **Zero-SSH via SSM Session Manager vs. Bastion Hosts:** Eliminated inbound port `22`, public SSH key pairs, and bastion host overhead by attaching an IAM instance profile (`AmazonSSMManagedInstanceCore`) and allowing only outbound HTTPS (`443`) to SSM endpoints.
* **Least-Privilege Provisioning Identity:** Separated the Terraform deployment user permissions from the EC2 runtime role, scoping `iam:PassRole` and `ssm:StartSession` strictly to explicit resource ARNs rather than wildcard (`*`) permissions.
* **Lab Cost vs. Network Isolation (`EC2.9` vs. `EC2.57`):** Live Powerpipe auditing flagged the default VPC subnet's auto-assigned public IP (`EC2.9`). Removing the public IP completely requires provisioning private VPC Interface Endpoints for SSM (`EC2.57`), which incur hourly charges—documented here as an explicit cost-vs-isolation trade-off for a zero-cost lab environment.

<img width="1908" height="908" alt="Screenshot 2026-12-04 114102" src="https://github.com/user-attachments/assets/8fb7197d-bb02-4ba0-b346-8a93d8c9e888" />
<img width="1910" height="926" alt="Screenshot 2026-12-04 114319" src="https://github.com/user-attachments/assets/99e87f85-2e67-4a4b-832e-0a86f1dee6e4" />
<img width="1907" height="791" alt="Screenshot 2026-12-04 121010" src="https://github.com/user-attachments/assets/838baafd-f739-4549-bdb6-4641b8e95cb9" />
<img width="1917" height="966" alt="Screenshot 2026-12-04 140820" src="https://github.com/user-attachments/assets/14d0ff23-9c6c-4cc8-a54a-3806d649bf4a" />
<img width="1906" height="887" alt="Screenshot 2026-12-04 141252" src="https://github.com/user-attachments/assets/bbbea1ab-3a04-4d77-89e0-764e6ee8bd18" />
<img width="1907" height="832" alt="Screenshot 2026-12-04 150254" src="https://github.com/user-attachments/assets/df4faf0b-1150-4ff2-9c40-6c388af6af7a" />
<img width="1917" height="971" alt="Screenshot 2026-12-05 104714" src="https://github.com/user-attachments/assets/33826f09-6a17-461c-beb4-7d38811b0506" />
<img width="1910" height="898" alt="Screenshot 2026-12-05 104732" src="https://github.com/user-attachments/assets/a288990e-cd27-47c2-9c70-b0bd19e97d66" />
