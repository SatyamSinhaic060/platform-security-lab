# End-to-End DevSecOps & AWS Platform Security Pipeline

A shift-left to runtime security pipeline demonstrating automated secret detection, SAST, IaC policy-as-code enforcement, least-privilege IAM deployment on AWS (`ap-southeast-2`), zero-SSH server access, and live Cloud Security Posture Management (CSPM) auditing.

---

## Architecture & Defense-in-Depth Flow

```text
[Developer Workstation (WSL2)]
   │  1. Pre-Commit Hooks: Gitleaks (Secrets) + Semgrep (SAST) + Checkov (IaC)
   ▼
[GitHub Actions CI Gate]
   │  2. Automated PR/Push Security Validation (Gitleaks + Semgrep + Checkov + Terraform Validate)
   ▼
[Hardened Terraform Provisioning (ap-southeast-2)]
   │  3. Scoped IAM Deployment Policy + IMDSv2 + Encrypted EBS + Zero-Ingress SG
   ▼
[Runtime Access & Live CSPM Audit]
      4. AWS SSM Session Manager (Zero-SSH) + Powerpipe / Steampipe Foundational Security Checks
