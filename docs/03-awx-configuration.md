# 3. AWX configuration

Do this in the AWX UI (http://localhost:8080) as `admin`.

## 3.1 Machine credential

**Resources > Credentials > Add**
- Name: `lab-ssh`
- Credential type: **Machine**
- Username: `ubuntu`
- SSH Private Key: paste the output of `cat ~/.ssh/awx_lab`
- Privilege Escalation Method: `sudo`

## 3.2 Inventory

**Resources > Inventories > Add > Add inventory**, name `kodekloud-lab`.

In **Hosts**, add `lab-1` and `lab-2`. For each, set Variables (YAML):

```yaml
ansible_host: <public IP of that server>
```

## 3.3 Project

**Resources > Projects > Add**
- Name: `lab-playbooks`
- Source Control Type: **Git**
- URL: `https://github.com/<your-github-username>/awx-claude-mcp-lab.git`

Wait for status **Successful**. The repo must be public, otherwise add a Source Control credential.

## 3.4 Job templates

**Resources > Templates > Add > Add job template**. For all four: inventory `kodekloud-lab`,
project `lab-playbooks`, credential `lab-ssh`.

| Template | Playbook | Privilege escalation |
|---|---|---|
| `lab-ping` | `playbooks/ping.yml` | no |
| `lab-system-info` | `playbooks/system_info.yml` | no |
| `lab-install-nginx` | `playbooks/install_nginx.yml` | **yes** |
| `lab-remove-nginx` | `playbooks/remove_nginx.yml` | **yes** |

Launch `lab-ping` yourself first. Green on both hosts means AWX can reach the servers.

## 3.5 A limited user for Claude

Do not give Claude the `admin` token.

1. **Access > Users > Add**: user `claude-svc`, type **Normal User**, set a password.
2. For each of the four templates: **Access > Add**, choose `claude-svc`, role **Execute**.
3. Open AWX in a private browser window, log in as `claude-svc`,
   then **Users > claude-svc > Tokens > Add** with scope **Write**. Copy the token (shown once).

Result: Claude can run only those four templates. Creating projects, credentials or inventories is refused by AWX.
