# Lab 7 — Kubernetes and CI/CD

## Environment

- EC2 workstation `t3.large` in `us-east-1`
- kubectl `v1.35.0`
- kind `v0.31.0` with Kubernetes `v1.35.0`
- One control-plane node and one worker node
- Week 4 Flask app, exposed on the workstation at `http://127.0.0.1:30080`

## Why kind on EC2

The lab permits `eks:CreateCluster`. The decision to use kind was based on cost. An EKS control plane under standard support costs $0.10 per hour, or about $73 for 730 hours, before worker nodes and storage. The control plane alone exceeds the $50 lab budget.

The existing Linux `t3.large` costs about $0.0835 per hour in `us-east-1`, or about $60.96 for 730 hours, before storage and other charges. kind runs on that workstation without a separate EKS control-plane charge. We run the workstation during lab sessions and stop it after the work is complete.

[AWS EKS pricing](https://aws.amazon.com/eks/pricing/) · [AWS EC2 T3 pricing](https://aws.amazon.com/ec2/instance-types/t3/)

## Labels and selectors

The Deployment and Service select Pods labeled `app: lab7-web`. The Deployment selector must match its Pod template labels or Kubernetes rejects the configuration. If the Service selector does not match, the Pods can still be healthy, but the Service has no matching endpoints to receive requests.

## Runner and network reachability

The kind Kubernetes API is bound to loopback on the EC2 workstation. A GitHub-hosted runner runs on a different machine and cannot reach that loopback address. The self-hosted runner runs on the workstation, where it can reach the API and load images into the kind nodes through Docker.

## Public repository risk

Untrusted workflow code can run on a self-hosted runner if a workflow gives it access to that runner. The deploy workflow runs on pushes to `main`, and pull requests use a GitHub-hosted runner for validation. Checkout uses a read-only GitHub token and does not persist its credentials. The deploy job uses a short-lived ServiceAccount token with permission to patch and watch only the `lab7-web` Deployment. The runner registration token and kubeconfig stay off Git.

Risk remains because the runner persists between jobs and runs as `ec2-user` with Docker access. If malicious code reaches that runner through a compromised account, dependency, or workflow change, it could access the host, locally available kubeconfigs, or instance-profile credentials if attached. Kubernetes RBAC limits the deploy token. It does not isolate the runner from the host.

[GitHub guidance on self-hosted runners](https://docs.github.com/en/actions/how-tos/manage-runners/self-hosted-runners/add-runners)

## Rollback

`kubectl rollout undo` restores a previous Deployment revision in the live cluster. Any bad source or workflow change committed to Git still needs a separate revert or fix.
