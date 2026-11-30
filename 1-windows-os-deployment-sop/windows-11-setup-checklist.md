# Standard Operating Procedure: Windows 11 Enterprise OS Installation & Laptop Provisioning

## 1. Pre-Installation Preparation
* **Boot Media:** Create a bootable USB drive using the official Windows 11 ISO (`GPT` partition scheme for `UEFI` boot).
* **BIOS/UEFI Configuration:** Enter BIOS (`F2` / `F12` / `Del`), verify **Secure Boot** is Enabled, **TPM 2.0** is Active, and **SATA/NVMe Mode** is set to `AHCI`.
* **Data Backup (If Re-imaging):** Back up user `Desktop`, `Documents`, `Downloads`, and Outlook `.pst`/signatures to OneDrive or external storage before formatting.

## 2. Clean OS Installation
1. Boot from USB media and select **Custom: Install Windows only (advanced)**.
2. Delete old system partitions on the primary NVMe/SSD drive and install Windows 11 Pro/Enterprise on the unallocated space.
3. Complete Out-of-Box Experience (OOBE) using a local IT admin account (`.\ITAdmin`) before joining the corporate domain.

## 3. Post-Install Driver, Update & Security Baseline
* **Drivers & Firmware:** Install chipset, Wi-Fi/Ethernet, graphics, and BIOS updates via Dell Command Update / Lenovo Vantage / HP Support Assistant.
* **Windows Updates:** Run **Settings -> Windows Update** until zero critical or security patches remain.
* **Disk Encryption:** Enable **BitLocker Drive Encryption** (`manage-bde -on C:`) and save the 48-digit recovery key to Active Directory / Entra ID.
* **Standard Software Stack:** Install Microsoft 365 Apps, company VPN client, Endpoint Antivirus/EDR agent, Adobe Reader, and Chrome/Edge.

## 4. Active Directory Domain Join & Verification
1. Rename the workstation following company naming convention (e.g., `DXB-FIN-LT014` for Dubai Finance Laptop 014).
2. Join the domain (`corp-example.local`) via **System Properties -> Computer Name -> Change**, reboot, and verify Group Policy application using `gpupdate /force` and `gpresult /r`.
3. Log in with the end user's domain account to initialize their profile, verify network drive mappings, and test Wi-Fi/printer connectivity before handover.
