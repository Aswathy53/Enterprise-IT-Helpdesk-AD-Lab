# Enterprise IT Infrastructure, Active Directory & Helpdesk Operations Lab

A practical **IT Support & Junior System Administrator** portfolio project demonstrating standardized Windows OS deployment, PowerShell Active Directory onboarding automation, infrastructure troubleshooting across networking/M365/virtualization/storage, and IT asset lifecycle management.

## Core Infrastructure Competencies Covered

| Domain | Practical Implementation in Repository | Key Tools & Protocols |
| :--- | :--- | :--- |
| **OS Deployment & Endpoint Support** | Standardized Windows 11 Enterprise provisioning SOP (`windows-11-setup-checklist.md`) | UEFI/GPT, Secure Boot, TPM 2.0, BitLocker (`manage-bde`), `gpupdate` |
| **Active Directory & Group Policy** | Automated CSV-to-AD user onboarding script (`onboard_users.ps1`) & lockout resolution (`INC-101`) | PowerShell (`New-ADUser`, `Add-ADGroupMember`), OUs, GPO Drive Mapping |
| **Core Networking & Remote Access** | Troubleshooting DHCP exhaustion, DNS caching, VLAN segmentation & VPN split-tunneling (`INC-102`, `INC-103`) | TCP/IP, DNS, DHCP, VLAN, SSL VPN, `ipconfig`, `nslookup`, `tracert` |
| **Microsoft 365 & Exchange** | Resolving Outlook modern authentication loops & Exchange shared mailbox delegation (`INC-104`) | Exchange Admin Center, M365 Identity Cache, `Add-RecipientPermission` |
| **Virtualization & Windows Server** | Hypervisor datastore latency remediation & Windows Server VM administration (`INC-105`) | Hyper-V, VMware ESXi, Windows Server 2022 (`DC01`, `EXCH01`, `FS01`) |
| **Storage (SAN/NAS) & Backups** | Windows File Server NTFS permission troubleshooting & NAS backup retention management (`INC-106`) | NTFS Security, Synology NAS, Backup Retention Policies |

## Repository Structure

```text
enterprise-it-helpdesk-ad-lab/
├── 1-windows-os-deployment-sop/
│   └── windows-11-setup-checklist.md        # Windows 11 OS install, drivers, BitLocker & domain join SOP
├── 2-active-directory-automation/
│   ├── new_hires.csv                        # HR onboarding dataset
│   └── onboard_users.ps1                    # PowerShell bulk AD account & security group script
├── 3-sysadmin-tickets-and-assets/
│   ├── infrastructure-ticket-log.md         # 6 L1/SysAdmin incident diagnostics & resolutions
│   └── it-asset-inventory.csv               # Endpoint, Windows Server, Hypervisor & NAS asset tracker
└── README.md
