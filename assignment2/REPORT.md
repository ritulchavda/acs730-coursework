# ACS730 Assignment 2

## Introduction

This assignment compares two ways to deploy the same Nginx web server on Amazon Linux 2023. In the first approach, Terraform launches an EC2 instance and Ansible configures it after launch. In the second, Packer builds a golden AMI with Nginx and the web page already installed. I measured how long each instance took to serve the Assignment 2 page.

## Dynamic inventory and Ansible role

The `amazon.aws.aws_ec2` inventory plugin discovers running instances in `us-east-1` with the tags `Lab=assignment2` and `Role=web`. It uses EC2 instance IDs as hostnames and places the matching instances in `role_web`.

The `webserver` role installs Nginx, renders `index.html` from a Jinja2 template, and enables and starts the service. A handler reloads Nginx when the page changes. The first run recorded `changed=4`. The second run against the same instance recorded `changed=0`, `unreachable=0`, and `failed=0`.

Evidence: [Inventory graph](evidence/inventory-graph.txt), [first run](evidence/idempotency-run1.txt), and [second run](evidence/idempotency-run2.txt).

## GitHub Actions and connection method

I chose **Option A, Ansible over AWS Systems Manager Session Manager (SSM)**. The workflow is configured to run Ansible immediately after `terraform apply`. It uses the `amazon.aws.aws_ssm` connection plugin, which is the current destination of the `community.aws.aws_ssm` redirect named in the assignment.

SSM lets the GitHub-hosted runner reach the instance with the same temporary AWS credentials used by Terraform. The existing S3 state bucket provides file transfer for Ansible. The instance security group has no inbound rules, and the workflow requires no SSH private key.

Workflow: [Assignment 2 Deploy](../.github/workflows/assignment2-deploy.yml). The deployment and cleanup passed in [GitHub Actions run #4](https://github.com/ritulchavda/acs730-coursework/actions/runs/46957931268). See the [pipeline screenshot](evidence/pipeline-run.png).

## Golden AMI and boot-time results

Packer installed and enabled Nginx, copied the rendered Assignment 2 page, and verified the HTTP response before creating the image. The AMI build took **5 minutes 14 seconds**. The golden instance served the page without running Ansible after launch.

Both tests used a `t3.micro` instance, the same subnet and security group, and the same readiness probe. The probe recorded the first successful local HTTP response containing the Assignment 2 page heading. The reported time is the difference between the EC2 launch timestamp and that response.

| Deployment method | Launch to HTTP readiness |
| --- | ---: |
| Terraform + Ansible | 64 seconds |
| Packer golden AMI | 19 seconds |

The golden AMI was **45 seconds faster** in this test, a reduction of about **70%**. Each approach was measured once, so the results describe these two launches.

Evidence: [Benchmark log](evidence/boot-to-ready.txt) and [golden AMI screenshot](evidence/golden-ami.png).

## Deployment comparison

For a team deploying dozens of times a day, I would recommend the golden AMI when the team can reuse a tested image across deployments. In this test, a fresh instance was ready in 19 seconds because the package installation and page configuration had already happened during the image build. Reusing a versioned AMI also gives replacement instances the same starting configuration and lets the team roll back to an earlier tested image. The team would still need to rebuild, test, and retire images as dependencies and security patches change. If every deployment required a new five-minute image build, the faster launch alone would not guarantee a faster release.

For a team deploying once a month, I would recommend Terraform plus Ansible when the extra launch time is acceptable. The team can keep package installation, service settings, and page changes in one role, review those changes in Git, and rerun the role against an existing instance. The trade-off is that each fresh deployment depends on the package repository and SSM being available when it runs. For this workload, the measured 45-second difference may be worth accepting in exchange for a simpler release process. If a monthly deployment also had a strict recovery-time target, I would reconsider the golden AMI.

## Conclusion and cleanup

Both approaches served the same page. Ansible proved repeatable through a zero-change second run, and Packer produced the faster launch in this benchmark. After testing, I terminated both benchmark instances, destroyed the Terraform security group, deregistered the golden AMI, and confirmed deletion of its backing snapshot. The existing S3 bucket was reused for file transfer.

Evidence: [Cleanup log](evidence/teardown.txt).
