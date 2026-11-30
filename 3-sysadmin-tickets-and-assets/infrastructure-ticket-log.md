# Enterprise IT Infrastructure & Helpdesk Incident Resolution Log

A structured log of Tier 1 / Junior System Administrator tickets demonstrating root-cause diagnostics across **Active Directory, Group Policy, DNS/DHCP, VPN/VLAN networking, Microsoft 365/Exchange, VMware/Hyper-V virtualization, and SAN/NAS storage backups**.

---

## Ticket #INC-101 | Active Directory Account Lockout & GPO Drive Mapping
* **Category:** Active Directory & Group Policy (`Windows Server 2022`)
* **Symptom:** Finance user `aisha.almansoori` reported repeated account lockouts every 15 minutes and missing `Z:\Finance-Share` network drive after a password change.
* **Root Cause:** Cached old domain credentials in Windows Credential Manager triggered invalid NTLM authentication attempts (`Event ID 4740` on `DC01`), locking the account and blocking Group Policy drive-map refresh.
* **Diagnostic & Resolution Steps:**
  1. Unlocked the user account in Active Directory Users and Computers (`Unlock-ADAccount -Identity aisha.almansoori`).
  2. Cleared stale entries under **Control Panel -> Credential Manager -> Windows Credentials**.
  3. Forced Group Policy and drive-map refresh on the client workstation:
```powershell
gpupdate /force
gpresult /r
