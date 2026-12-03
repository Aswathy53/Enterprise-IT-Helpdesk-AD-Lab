# Enterprise Active Directory Infrastructure & Incident Triage Lab

A hands-on Windows Server 2022 enterprise identity, network services, Group Policy hardening, and Tier-1/Tier-2 IT & SOC incident triage lab built on VirtualBox.

## Lab Architecture & Specifications

| Component | Configuration |
| :--- | :--- |
| **Domain Controller** | `CORP-DC01` (Windows Server 2022 Standard) |
| **Active Directory Domain** | `corp-example.local` (NetBIOS: `CORP`) |
| **Static Server IP / DNS** | `192.168.56.10` / `255.255.255.0` (Host-Only LAN) |
| **DHCP Scope (`CORP-LAN`)** | `192.168.56.100` – `192.168.56.150` (AD-Authorized) |
| **Organizational Units** | `CORP-Departments` → `Finance`, `HR`, `IT`, `Sales`, `Workstations`, `Disabled-Accounts` |
| **RBAC Security Groups** | `GRP-Finance-RW`, `GRP-HR-RW`, `GRP-Sales-RW`, `GRP-IT-Admins`, `GRP-All-Staff` |
| **Departmental SMB Shares** | `\\CORP-DC01\Finance`, `\HR`, `\Sales`, `\Company-Public` (NTFS inheritance disabled; least-privilege ACLs) |

---

## Implementation Stages

### Stage 1: Core Infrastructure & Domain Promotion
* Configured static IPv4 addressing (`192.168.56.10`) and promoted `CORP-DC01` to a Primary Domain Controller with integrated **AD DS**, **DNS**, and **DHCP** server roles.

### Stage 2: Automated User Provisioning, DHCP & Least-Privilege File Shares
* Automated creation of 6 departmental Organizational Units, 5 Role-Based Access Control (RBAC) security groups, and 15 corporate user accounts via PowerShell (`scripts/01-provision-ad-users.ps1`).
* Authorized Windows DHCP in Active Directory and activated scope `192.168.56.0` (`scripts/02-configure-dhcp-shares.ps1`).
* Provisioned departmental SMB shares with broken NTFS inheritance so only authorized department groups and `Domain Admins` hold access.

### Stage 3: Group Policy Hardening & Security Event Auditing
* Enforced domain-wide password and lockout controls via **Default Domain Policy**:
  * Minimum Password Length: **10 characters**
  * Account Lockout Threshold: **3 invalid logon attempts** (30-minute lockout duration)
* Created and linked **`GPO-Workstation-Baseline`** to `OU=Workstations`.
* Enabled granular Windows Security Event Log auditing (`auditpol`) for **Logon**, **Account Lockout**, **User Account Management**, and **Security Group Management**.

---

## Operational IT Helpdesk & SOC Incident Triage

| Ticket | Category | Investigation & Remediation Summary | Evidence |
| :--- | :--- | :--- | :--- |
| **INC-101** | **Brute-Force Lockout Triage** | Investigated lockout reported by `a.nair`. Correlated `Event ID 4625` (SubStatus `0xc000006a`) and `Event ID 4740` in Security logs to confirm failed authentication burst, unlocked the account (`Unlock-ADAccount`), and verified `Event ID 4767`. | `screenshots/05-inc101-lockout-triage.png` |
| **INC-102** | **Department Transfer & RBAC** | Migrated `d.mohan` from `OU=Sales` to `OU=Finance`, updated job title metadata, revoked `GRP-Sales-RW` to prevent privilege creep, assigned `GRP-Finance-RW`, and validated live SMB access to `\\CORP-DC01\Finance`. | `screenshots/06-inc102-rbac-transfer.png` |
| **INC-103** | **Privilege Escalation Audit** | Detected unauthorized addition of Sales user `a.thomas` to `GRP-IT-Admins` via `Event ID 4728` audit logs. Immediately removed the unauthorized membership and verified group integrity. | `screenshots/07-inc103-privilege-audit.png` |
| **INC-104** | **Employee Offboarding** | Executed urgent offboarding for `r.george`: stripped all security group memberships, disabled the account, stamped ticket metadata in `Description`, and quarantined the object in `OU=Disabled-Accounts`. | `screenshots/08-inc104-offboarding.png` |

---

## Repository Structure

```text
├── README.md
├── scripts/
│   ├── 01-provision-ad-users.ps1
│   └── 02-configure-dhcp-shares.ps1
└── screenshots/
    ├── 01-ad-ou-structure.png
    ├── 02-dhcp-active-scope.png
    ├── 03-smb-shares-ntfs.png
    ├── 04-gpo-baseline-audit.png
    ├── 05-inc101-lockout-triage.png
    ├── 06-inc102-rbac-transfer.png
    ├── 07-inc103-privilege-audit.png
    └── 08-inc104-offboarding.png