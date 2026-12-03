# 02-configure-dhcp-shares.ps1
# Configures AD-Authorized DHCP Scope and Least-Privilege Departmental SMB Shares

Import-Module DhcpServer

# 1. Authorize DHCP in Active Directory & Configure Scope (192.168.56.100 - 192.168.56.150)
Add-DhcpServerInDC -DnsName "corp-dc01.corp-example.local" -IPAddress 192.168.56.10
Add-DhcpServerv4Scope -Name "CORP-LAN" -StartRange 192.168.56.100 -EndRange 192.168.56.150 -SubnetMask 255.255.255.0 -State Active
Set-DhcpServerv4OptionValue -ScopeId 192.168.56.0 -DnsServer 192.168.56.10 -DnsDomain "corp-example.local"

# 2. Provision Departmental SMB File Shares with Broken NTFS Inheritance
$Shares = @(
    @{Name="Finance";        Path="C:\Shares\Finance";        Group="CORP\GRP-Finance-RW"},
    @{Name="HR";             Path="C:\Shares\HR";             Group="CORP\GRP-HR-RW"},
    @{Name="Sales";          Path="C:\Shares\Sales";          Group="CORP\GRP-Sales-RW"},
    @{Name="Company-Public"; Path="C:\Shares\Company-Public"; Group="CORP\GRP-All-Staff"}
)

foreach ($s in $Shares) {
    New-Item -ItemType Directory -Path $s.Path -Force | Out-Null

    # Disable NTFS inheritance and strip inherited rules
    $acl = Get-Acl $s.Path
    $acl.SetAccessRuleProtection($true, $false)

    # Grant FullControl to SYSTEM and Domain Admins, Modify to assigned RBAC group
    $sysRule   = New-Object System.Security.AccessControl.FileSystemAccessRule("NT AUTHORITY\SYSTEM", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
    $adminRule = New-Object System.Security.AccessControl.FileSystemAccessRule("CORP\Domain Admins", "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
    $deptRule  = New-Object System.Security.AccessControl.FileSystemAccessRule($s.Group, "Modify", "ContainerInherit,ObjectInherit", "None", "Allow")

    $acl.AddAccessRule($sysRule)
    $acl.AddAccessRule($adminRule)
    $acl.AddAccessRule($deptRule)
    Set-Acl -Path $s.Path -AclObject $acl

    # Publish SMB Share
    New-SmbShare -Name $s.Name -Path $s.Path -FullAccess "CORP\Domain Admins" -ChangeAccess $s.Group
}

# Create sample confidential file for RBAC validation
"Confidential - Finance Department Document (corp-example.local)" | Out-File "C:\Shares\Finance\Q4_Payroll_Summary.txt"