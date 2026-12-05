.PHONY: scan-all audit-aws

scan-all:
	gitleaks detect --source .
	semgrep scan --config p/terraform --config p/secrets --error
	checkov -d . --quiet --compact
	trivy config . --severity HIGH,CRITICAL

audit-aws:
	cd ~/aws-powerpipe && powerpipe benchmark run aws_compliance.benchmark.foundational_security_ec2 --output=brief --export=ec2_latest.json
