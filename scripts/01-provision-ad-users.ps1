# 01-provision-ad-users.ps1
# Automates Organizational Units, RBAC Security Groups, and 15 Corporate Users for corp-example.local

Import-Module ActiveDirectory

$DomainDN = "DC=corp-example,DC=local"
$RootOU = "OU=CORP-Departments,$DomainDN"

# 1. Create Parent and Departmental OUs
New-ADOrganizationalUnit -Name "CORP-Departments" -Path $DomainDN -ProtectedFromAccidentalDeletion $true
$OUs = @("Finance", "HR", "IT", "Sales", "Workstations", "Disabled-Accounts")
foreach ($OU in $OUs) {
    New-ADOrganizationalUnit -Name $OU -Path $RootOU -ProtectedFromAccidentalDeletion $true
}

# 2. Create RBAC Global Security Groups
New-ADGroup -Name "GRP-All-Staff"   -GroupScope Global -GroupCategory Security -Path $RootOU
New-ADGroup -Name "GRP-Finance-RW"  -GroupScope Global -GroupCategory Security -Path "OU=Finance,$RootOU"
New-ADGroup -Name "GRP-HR-RW"       -GroupScope Global -GroupCategory Security -Path "OU=HR,$RootOU"
New-ADGroup -Name "GRP-Sales-RW"    -GroupScope Global -GroupCategory Security -Path "OU=Sales,$RootOU"
New-ADGroup -Name "GRP-IT-Admins"   -GroupScope Global -GroupCategory Security -Path "OU=IT,$RootOU"

# Nest GRP-IT-Admins into Domain Admins for tiered administrative delegation
Add-ADGroupMember -Identity "Domain Admins" -Members "GRP-IT-Admins"

# 3. Provision Corporate Users
$DefaultPassword = ConvertTo-SecureString "CorpUser@2026!" -AsPlainText -Force

$Users = @(
    @{Name="Aarav Nair";      Sam="a.nair";     Dept="Finance"; Title="Senior Accountant";        Group="GRP-Finance-RW"},
    @{Name="Siddharth Joshi"; Sam="s.joshi";    Dept="Finance"; Title="Financial Analyst";        Group="GRP-Finance-RW"},
    @{Name="Meera Krishnan";  Sam="m.krishnan"; Dept="Finance"; Title="Payroll Specialist";       Group="GRP-Finance-RW"},
    @{Name="Rohan George";    Sam="r.george";   Dept="HR";      Title="HR Generalist";            Group="GRP-HR-RW"},
    @{Name="Neha Varma";      Sam="n.varma";    Dept="HR";      Title="Talent Acquisition Lead";  Group="GRP-HR-RW"},
    @{Name="Kavya Menon";     Sam="k.menon";    Dept="HR";      Title="HR Coordinator";           Group="GRP-HR-RW"},
    @{Name="Vikram Nambiar";  Sam="v.nambiar";  Dept="IT";      Title="Systems Administrator";    Group="GRP-IT-Admins"},
    @{Name="Anjali Kurian";   Sam="a.kurian";   Dept="IT";      Title="SOC Analyst L1";           Group="GRP-IT-Admins"},
    @{Name="Devika Suresh";   Sam="d.suresh";   Dept="IT";      Title="Network & Infrastructure"; Group="GRP-IT-Admins"},
    @{Name="Divya Mohan";     Sam="d.mohan";    Dept="Sales";   Title="Account Executive";        Group="GRP-Sales-RW"},
    @{Name="Arjun Thomas";    Sam="a.thomas";   Dept="Sales";   Title="Sales Representative";     Group="GRP-Sales-RW"},
    @{Name="Nikhil Mathew";   Sam="n.mathew";   Dept="Sales";   Title="Business Development";     Group="GRP-Sales-RW"},
    @{Name="Sneha Pillai";    Sam="s.pillai";   Dept="Sales";   Title="Regional Sales Lead";      Group="GRP-Sales-RW"},
    @{Name="Rahul Das";       Sam="r.das";      Dept="Sales";   Title="Inside Sales Associate";   Group="GRP-Sales-RW"},
    @{Name="Pooja Shenoy";    Sam="p.shenoy";   Dept="Finance"; Title="Accounts Payable";         Group="GRP-Finance-RW"}
)

foreach ($u in $Users) {
    $Given, $Surname = $u.Name.Split(" ")
    New-ADUser -Name $u.Name `
               -GivenName $Given `
               -Surname $Surname `
               -SamAccountName $u.Sam `
               -UserPrincipalName "$($u.Sam)@corp-example.local" `
               -Department $u.Dept `
               -Title $u.Title `
               -Path "OU=$($u.Dept),$RootOU" `
               -AccountPassword $DefaultPassword `
               -Enabled $true

    Add-ADGroupMember -Identity "GRP-All-Staff" -Members $u.Sam
    Add-ADGroupMember -Identity $u.Group -Members $u.Sam
}