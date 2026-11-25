# 2. Target servers (two Linux servers)

AWX connects to these over SSH. Any two reachable Linux servers work. This lab used two
EC2 instances from a KodeKloud AWS playground session (temporary, about 2 hours).
Playground limits (regions, instance types) vary, so use what it allows.

## 2.1 Create an SSH key (in Ubuntu on the laptop)

```bash
ssh-keygen -t ed25519 -f ~/.ssh/awx_lab -N ""
cat ~/.ssh/awx_lab.pub
```

The private key `~/.ssh/awx_lab` stays on the laptop and goes into AWX later. Never commit it.

## 2.2 Create two instances

1. AWS console: **EC2 > Key pairs > Actions > Import key pair**, paste the public key.
2. Launch **2 instances**: Ubuntu 24.04, `t2.micro` or `t3.micro`, public IP enabled,
   using that key pair. Name them `lab-1` and `lab-2`.
3. Security group: allow **SSH (22)** inbound (from your IP, or anywhere for a short lab).
   Allow **HTTP (80)** too if you want to open the nginx test page in a browser.
4. Note both public IPs. Default login user on Ubuntu is `ubuntu`.

## 2.3 Test SSH from the laptop

```bash
ssh -i ~/.ssh/awx_lab ubuntu@<server-1-ip> hostname
ssh -i ~/.ssh/awx_lab ubuntu@<server-2-ip> hostname
```

If it times out, outbound SSH is probably blocked by the company network or proxy.

## 2.4 When the playground restarts

Public IPs change. Update `ansible_host` for each host in the AWX inventory
(see [03-awx-configuration.md](03-awx-configuration.md)). Nothing else changes.
