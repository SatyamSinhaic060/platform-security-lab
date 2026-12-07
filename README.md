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

## Security Validation & Fault-Injection Testing

To verify that every layer of the **Shift-Left to Runtime** pipeline fails closed rather than silently passing misconfigurations, each control was validated using controlled fault injection. All test mutations were reverted immediately after verification.

### Summary of Fault-Injection Results

| Layer | Tool | Injected Fault / Test Case | Expected & Observed Outcome |
| :--- | :--- | :--- | :--- |
| **Pre-Commit & CI Secrets** | **Gitleaks** | Added a non-allowlisted synthetic AWS Access Key ID (`AKIA...`) to `app.py` | Blocked commit (`RuleID: aws-access-token`, exit code `1`) via `--no-git` working-tree scan |
| **SAST & Secret Analysis** | **Semgrep** | Introduced hardcoded credentials and unsafe `subprocess(..., shell=True)` sinks in `app.py` | Blocked commit & CI (`1 blocking finding`, exit code `1`) via AST rule analysis |
| **IaC Policy-as-Code** | **Checkov** | Downgraded EC2 `metadata_options` from `http_tokens = "required"` (IMDSv2) to `"optional"` | Failed check **`CKV_AWS_79`** (*Ensure IMDSv2 is enabled*, exit code `1`) before `terraform apply` |
| **IaC Graph Integrity** | **Terraform** | Referenced an undeclared security group (`aws_security_group.broken_web_sg.id`) in `main.tf` | `terraform validate` failed fast (`Reference to undeclared resource`, exit code `1`) |
| **IAM Least Privilege** | **AWS IAM** | Attempted unauthorized `ec2:AuthorizeSecurityGroupIngress` and `iam:PassRole` on an admin role | Blocked with `UnauthorizedOperation` / `implicitDeny`; `PassRole` allowed only for scoped EC2 role |
| **Runtime Drift (CSPM)** | **Powerpipe** | Manually opened inbound **SSH (`TCP 22`)** from `0.0.0.0/0` on `hardened-web-ec2-sg` in AWS Console | Flagged **`EC2.19`** & **`EC2.18`** (`ALARM — HIGH`) while confirming **`EC2.8`** (IMDSv2) & **`EC2.3`** (EBS) `OK` |

---

### Evidence & Screenshots

#### 1. Secret Detection (`Gitleaks`)
* **Test:** Added a synthetic AWS key to `app.py` and executed `pre-commit` / `gitleaks detect --no-git --source .`. *(Note: AWS's `AKIAIOSFODNN7EXAMPLE` doc string is allowlisted by default in Gitleaks, so a non-example `AKIA` key was used to verify true-positive blocking.)*
* **Result:** Blocked before entering Git history (`RuleID: aws-access-token`, exit code `1`).

<img width="1916" height="956" alt="Screenshot 2026-12-07 155159" src="https://github.com/user-attachments/assets/431ef404-f7f2-43e8-b302-ddba913af00b" />
<img width="1907" height="817" alt="Screenshot 2026-12-07 155656" src="https://github.com/user-attachments/assets/8605225c-52a7-45c5-b3cb-43df243e8f39" />


---

#### 2. Static Application Security Testing (`Semgrep`)
* **Test:** Staged insecure Python patterns and hardcoded secret patterns in `app.py`.
* **Result:** Semgrep flagged the blocking vulnerability and exited non-zero (`1`), preventing commit and failing the GitHub Actions security gate.

<img width="1911" height="966" alt="Screenshot 2026-12-07 155931" src="https://github.com/user-attachments/assets/18c80821-d9b4-493f-8adc-0708ffff8cc4" />


---

#### 3. Infrastructure-as-Code Policy Enforcement (`Checkov`)
* **Test:** Modified `main.tf` to allow IMDSv1 (`http_tokens = "optional"`).
* **Result:** Checkov caught the SSRF credential-theft risk and failed **`CKV_AWS_79`**, stopping deployment prior to `terraform plan`/`apply`.

<img width="1912" height="952" alt="Screenshot 2026-12-07 160257" src="https://github.com/user-attachments/assets/b51de1f3-3bc6-4526-8e68-f9059c29b71d" />


---

#### 4. Terraform Configuration & Dependency Validation (`terraform validate`)
* **Test:** Injected a broken resource reference in `aws_instance.web`.
* **Result:** `terraform validate` caught the invalid dependency graph in under one second without touching AWS credentials or remote state.

<img width="1781" height="450" alt="Screenshot 2026-12-07 160545" src="https://github.com/user-attachments/assets/bc391dd0-8edf-4f32-93cd-aafe1c0d46cd" />


---

#### 5. Identity & Privilege Escalation Guardrails (`AWS IAM`)
* **Test:** Verified that the deployment identity cannot modify security group ingress rules (`UnauthorizedOperation`) and simulated `iam:PassRole` against an unapproved administrative role.
* **Result:** Denied unauthorized API calls and `PassRole` escalation (`implicitDeny`), permitting `PassRole` strictly for the scoped EC2 lab role ARN.

<img width="1912" height="116" alt="Screenshot 2026-12-07 160911" src="https://github.com/user-attachments/assets/69e7f5c7-4034-4fcf-94c7-ad3375a1bdad" />


---

#### 6. Runtime Configuration Drift Detection (`Powerpipe` + `Steampipe`)
* **Test:** Simulated out-of-band "Click-Ops" drift by manually adding an inbound `TCP 22` (`0.0.0.0/0`) rule to `hardened-web-ec2-sg` in `ap-southeast-2`, then ran `powerpipe benchmark run aws_compliance.benchmark.foundational_security_ec2`.
* **Result:** Powerpipe immediately raised **`EC2.19`** (`ALARM`) for unrestricted high-risk port exposure while confirming **`EC2.8`** (IMDSv2) and **`EC2.3`** (EBS encryption) remained compliant (`OK`). Drift was remediated and lab resources destroyed via `terraform destroy` (`$0` ongoing cost).

<img width="1911" height="982" alt="Screenshot 2026-12-07 162012" src="https://github.com/user-attachments/assets/e6f22f1b-f2f2-4d74-9e16-787ea0ff8ec7" />
<img width="1912" height="972" alt="Screenshot 2026-12-07 162028" src="https://github.com/user-attachments/assets/7afd5980-6135-4825-bded-b58fcbffe212" />
