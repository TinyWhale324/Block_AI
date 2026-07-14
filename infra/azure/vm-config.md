# =============================================================================
# infra/azure/vm-config.md
# Documents the Azure VM configuration used in this project.
# =============================================================================

# Microsoft Azure VM Configuration

## VM Details

| Property | Value |
|---|---|
| **VM Size** | `Standard_B1s` (1 vCPU, 1 GiB RAM) |
| **OS Image** | Ubuntu Server 22.04 LTS (Gen2) |
| **Region** | `Central India` |
| **OS Disk** | 30 GiB Standard SSD |
| **Authentication** | SSH public key |

## Network Security Group Rules

| Direction | Protocol | Port | Source | Purpose |
|---|---|---|---|---|
| Inbound | TCP | 22 | My IP only | SSH access |
| Outbound | All | All | Any | General egress |

## Provisioning Steps

1. Create the VM via Azure CLI:
   ```bash
   az vm create \
     --resource-group ai-blocker-rg \
     --name ai-blocker-vm \
     --image Ubuntu2204 \
     --size Standard_B1s \
     --admin-username azureuser \
     --ssh-key-values ~/.ssh/id_ed25519.pub \
     --location centralindia
   ```

2. Open SSH port:
   ```bash
   az vm open-port --port 22 --resource-group ai-blocker-rg --name ai-blocker-vm
   ```

3. SSH into the VM:
   ```bash
   ssh azureuser@<PUBLIC_IP>
   ```

4. Run the bootstrap script:
   ```bash
   scp infra/azure/bootstrap-azure.sh azureuser@<PUBLIC_IP>:~/
   ssh azureuser@<PUBLIC_IP> "sudo bash ~/bootstrap-azure.sh"
   ```

## Usage Notes

- VM is deallocated when not in use (`az vm deallocate`) to avoid compute charges
- Storage charges still apply when deallocated — acceptable for development
- Public IP is dynamic; reassigned on each start
