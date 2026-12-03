# Project 13: deploy to AWS with Terraform

Terraform creates **one EC2 machine**. On its first boot, the setup script
installs Docker, kind, kubectl, and Git; clones the public project at the
specified commit; and runs the existing `bootstrap.sh` as the `ubuntu` user.
The bootstrap creates a kind cluster with one control plane and two workers.
All Kubernetes resources run inside kind on that one machine.

This is not EKS. The project still uses raw manifests and `kubectl`; it does
not use Helm, Kustomize, or GitHub Actions to contact the cluster.

## What you need

- An active AWS Learner Lab with valid temporary AWS CLI credentials.
- AWS CLI, Terraform 1.3 or newer, Git, and an SSH client on your laptop.
- An existing default VPC and default subnet with internet access in the lab
  region. This configuration chooses a default subnet in an availability zone
  that offers the selected instance type.
- An existing EC2 key pair in that region and its matching private key.
- Your laptop's current public IPv4 address.
- Permission and budget to launch the instance and a 30 GiB disk.

The default size is `m5.large`, matching the current Week 02 Terraform example.
Lab rules and availability can differ. The image is Canonical's latest matching
Ubuntu 24.04 x86_64 image; the selected AMI and OS packages can change over
time. The setup pins kind v0.27.0 and kubectl v1.32.2 with checksums.

The default repository is public. For a public fork, set `project_url` to the
fork. Private repositories are not supported by this setup. Do not put
credentials in the URL or in Terraform variables.

## 1. Clone the repository

On your laptop:

```bash
git clone https://github.com/lasskonneh/clo835-hpa-project.git
cd clo835-hpa-project
git rev-parse HEAD
```

Copy the full 40-character commit hash. It must already be pushed to the
public repository and contain the project bootstrap and manifests.

## 2. Configure AWS

Start your Learner Lab and configure AWS CLI with the lab's temporary access
key, secret key, **and session token**, following the lab instructions. They
expire; refresh them when needed. Never commit or share credentials.

Check the current identity:

```bash
aws sts get-caller-identity
```

## 3. Create your local settings

Create `aws/terraform.tfvars` from `aws/terraform.tfvars.example` and fill in:

- `region`: the lab region.
- `key_name`: your existing EC2 key pair's name, not the `.pem` file path.
- `ssh_cidr`: your current public IPv4 address followed by `/32`.
- `project_commit`: the full commit hash from step 1.

On Windows PowerShell, from the project root:

```powershell
cd .\aws
Copy-Item .\terraform.tfvars.example .\terraform.tfvars
notepad .\terraform.tfvars
```

Only copy the example if `terraform.tfvars` does not already exist. Edit it
without overwriting any existing settings. To find your public IPv4 address:

```powershell
(Invoke-RestMethod https://checkip.amazonaws.com).Trim()
```

On Linux or macOS, use `cd aws`, `cp terraform.tfvars.example terraform.tfvars`,
and your text editor. If a lab specifically requires an existing instance
profile, set `lab_instance_profile` to the name provided by the lab; attaching
it gives the EC2 host that role's permissions. Do not create a new IAM role.

Never commit `terraform.tfvars`, Terraform state, credentials, or private keys.
The `aws/.gitignore` protects common local files; review `git status` before
committing. Keep the provider lock file `.terraform.lock.hcl` in Git.

## 4. Create the EC2 host

From `aws/`:

```bash
terraform init
terraform validate
terraform plan
```

Review the plan, the instance size, and the cost. The plan should create one
EC2 instance and one security group. When ready:

```bash
terraform apply
```

Type `yes` to approve. The EC2 instance and its storage use lab credits.
Terraform completing means the instance exists; it does **not** mean the
project has finished installing. First-boot setup runs in the background.

Changing the commit, repository URL, or setup template changes EC2 user data.
This configuration replaces the instance when user data changes, deleting its
root disk and cluster. Always inspect the plan before applying a change.

## 5. Connect and check setup

From the same `aws/` directory, get the address:

```bash
terraform output -raw public_ip
```

Connect using your matching private key and the printed IP. For example, on
Windows PowerShell:

```powershell
$EC2_IP = terraform output -raw public_ip
ssh -i C:\Users\lassk\CLO835\clo835.pem "ubuntu@$EC2_IP"
```

Wait a little if SSH is not available yet. From EC2, wait for setup:

```bash
sudo cloud-init status --wait
```

If it reports an error, inspect the actual log instead of assuming success:

```bash
sudo tail -n 100 /var/log/hpa-project-setup.log
sudo tail -n 100 /var/log/cloud-init-output.log
```

On success, confirm the project is running:

```bash
cd ~/clo835-hpa-project
git rev-parse HEAD
kubectl get nodes
kubectl get pods -n 102783255-hpa
kubectl get hpa -n 102783255-hpa
kubectl top pods -n 102783255-hpa
```

The commit should match `project_commit`. The three kind nodes should be
Ready and the application pod should be ready. Follow `runbook.md` on this
EC2 host for the live demo. No public application port is needed: the load Job
talks to the Service inside the cluster.

The security group allows SSH only from `ssh_cidr`. If your public IP changes,
update it and review/apply the Terraform plan. If the lab stops and restarts
EC2, the instance public IP can change; look it up in the AWS console. Review
`terraform plan -refresh-only` and use `terraform apply -refresh-only` if you
want Terraform's stored output updated.

## 6. Remove resources when done

Exit SSH. From the same `aws/` directory with valid credentials and state:

```bash
terraform destroy
```

Review the plan before typing `yes`. This deletes the instance and its root
disk, including the kind cluster and any data on that disk. Keep state private
until after cleanup; losing it makes resource management harder.

## Reproducibility limits

The existing root `bootstrap.sh` still works independently on a suitable host
with Docker, kind, and kubectl. This AWS workflow provisions a host separately
and invokes that same script. It pins the selected Git commit and tool versions,
but the latest AMI, OS packages, and mutable container image tags may change.
Verify a clean deployment in the actual lab before claiming an end-to-end pass.




