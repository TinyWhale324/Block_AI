# =============================================================================
# infra/aws/instance-config.md
# Documents the EC2 instance configuration used in this project.
# =============================================================================

# AWS EC2 Instance Configuration

## Instance Details

| Property | Value |
|---|---|
| **Instance Type** | `t3.micro` (dev) / `t3.medium` (test runs) |
| **AMI** | Ubuntu Server 22.04 LTS (`ami-0c7217cdde317cfec`) |
| **Region** | `ap-south-1` (Mumbai) |
| **Storage** | 20 GiB gp3 EBS |
| **Key Pair** | SSH key pair (Ed25519) — private key stored locally |

## Security Group Rules

| Type | Protocol | Port | Source | Purpose |
|---|---|---|---|---|
| Inbound | TCP | 22 | My IP only | SSH access |
| Outbound | All | All | 0.0.0.0/0 | General egress |

## Provisioning Steps

1. Launch instance via AWS Console or CLI:
   ```bash
   aws ec2 run-instances \
     --image-id ami-0c7217cdde317cfec \
     --instance-type t3.micro \
     --key-name your-key-pair \
     --security-group-ids sg-xxxxxxxx \
     --region ap-south-1
   ```

2. SSH into the instance:
   ```bash
   ssh -i ~/.ssh/your-key.pem ubuntu@<PUBLIC_IP>
   ```

3. Run the bootstrap script:
   ```bash
   scp infra/aws/bootstrap-ec2.sh ubuntu@<PUBLIC_IP>:~/
   ssh -i ~/.ssh/your-key.pem ubuntu@<PUBLIC_IP> "sudo bash ~/bootstrap-ec2.sh"
   ```

## Usage Notes

- Instance is stopped when not in use to avoid charges
- Elastic IP is **not** attached — IP changes on restart (acceptable for dev use)
- Snapshots taken before major dependency changes
