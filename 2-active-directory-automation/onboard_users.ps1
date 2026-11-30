<#
.SYNOPSIS
    Automates Active Directory user provisioning from an HR CSV file.
.DESCRIPTION
    Reads new_hires.csv, creates domain accounts in department OUs, enforces
    initial password reset, and assigns department security groups for file server & M365 access.
#>

Import-Module ActiveDirectory

$CsvPath = ".\new_hires.csv"
$Domain = "corp-example.local"
$DefaultPassword = ConvertTo-SecureString "Welcome@2026!" -AsPlainText -Force

$Users = Import-Csv -Path $CsvPath

foreach ($User in $Users) {
    $SamAccount = $User.Username
    $Upn = "$SamAccount@$Domain"
    $FullName = "$($User.FirstName) $($User.LastName)"
    $TargetOU = "OU=$($User.Department),OU=Corporate-Users,DC=corp-example,DC=local"
    $DeptGroup = "GRP-$($User.Department)-Access"

    # Skip if account already exists
    if (Get-ADUser -Filter "SamAccountName -eq '$SamAccount'" -ErrorAction SilentlyContinue) {
        Write-Warning "User '$SamAccount' already exists. Skipping."
        continue
    }

    try {
        New-ADUser `
            -Name $FullName `
            -GivenName $User.FirstName `
            -Surname $User.LastName `
            -SamAccountName $SamAccount `
            -UserPrincipalName $Upn `
            -Title $User.JobTitle `
            -Department $User.Department `
            -Office $User.Office `
            -Path $TargetOU `
            -AccountPassword $DefaultPassword `
            -ChangePasswordAtLogon $true `
            -Enabled $true

        # Assign department security group (maps shared folders & M365 group policies)
        Add-ADGroupMember -Identity $DeptGroup -Members $SamAccount

        Write-Host "[SUCCESS] Provisioned $FullName ($Upn) in $TargetOU" -ForegroundColor Green
    }
    catch {
        Write-Error "[FAILED] Could not provision $SamAccount : $_"
    }
}
