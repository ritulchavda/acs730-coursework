# Lab 8 - Security and Policy-as-Code

## 1. Security Findings

I configured a security group that allowed SSH access from 0.0.0.0/0 and created an unencrypted EBS volume in Terraform. tfsec reported a CRITICAL finding for public SSH access and a HIGH finding for the unencrypted volume. An attacker could attempt unauthorized SSH access, while unencrypted storage could expose sensitive data. I restricted SSH access to a single /32 address and enabled EBS encryption.

## 2. CI Security Gate

The GitHub Actions workflow runs `tfsec lab8 --minimum-severity HIGH`. The initial scan returned exit code 1 because of the security findings. I configured `tfsec (HIGH and above)` as a required status check on main. This blocked the normal merge process until the findings were resolved. After correcting the configuration, the local scan returned exit code 0.

## 3. Suppression Justification

I suppressed the LOW severity finding `aws-ec2-volume-encryption-customer-key`. The EBS volume still has encryption enabled using the default encryption key. Since this is a temporary educational environment with no sensitive workload data, managing a separate customer-managed KMS key would add unnecessary complexity. The suppression applies only to this volume and includes my name, justification and date.

## 4. LabRole vs voclabs

My EC2 workstation used LabRole through its instance profile, while AWS CloudShell used voclabs. Both identities successfully created IAM policies in my Learner Lab environment, and I deleted both temporary policies afterward. Neither test returned AccessDenied. These roles can have different permissions, so a deployment that works locally may fail in CI if the pipeline uses an identity that lacks a required permission.
