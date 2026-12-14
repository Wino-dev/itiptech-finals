#Requires -RunAsAdministrator

function Wait-AnyKey {
    Write-Host "`nPress any key to exit..."
    [Console]::ReadKey($true) | Out-Null
}

# [2] Create a new local user
function New-UserAccount {
    $name = "$(Read-Host 'New username (max 20 characters)')".Trim()
    if (-not $name) {
        Write-Host "Username cannot be empty." -ForegroundColor Red
        return
    }
    $password = Read-Host "Password" -AsSecureString
    try {
        New-LocalUser -Name $name -Password $password -ErrorAction Stop | Out-Null
        # Add to the Users group (by SID, works in any Windows language)
        Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $name -ErrorAction Stop
        Write-Host "User '$name' created." -ForegroundColor Green
    } catch {
        Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# [3] Edit an existing user
function Edit-UserAccount {
    $name = "$(Read-Host 'Username to edit')".Trim()
    if (-not $name) {
        Write-Host "Username cannot be empty." -ForegroundColor Red
        return
    }
    try {
        Get-LocalUser -Name $name -ErrorAction Stop | Out-Null

        $fullName = Read-Host "New full name (Enter to skip)"
        if ($fullName) { Set-LocalUser -Name $name -FullName $fullName -ErrorAction Stop }

        $description = Read-Host "New description, max 48 characters (Enter to skip)"
        if ($description) { Set-LocalUser -Name $name -Description $description -ErrorAction Stop }

        $password = Read-Host "New password (Enter to skip)" -AsSecureString
        if ($password.Length -gt 0) { Set-LocalUser -Name $name -Password $password -ErrorAction Stop }

        Write-Host "Finished editing '$name'." -ForegroundColor Green
    } catch {
        Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# [4] Delete a local user
function Remove-UserAccount {
    $name = "$(Read-Host 'Username to delete')".Trim()
    if (-not $name) {
        Write-Host "Username cannot be empty." -ForegroundColor Red
        return
    }
    if ($name -eq $env:USERNAME) {
        Write-Host "You cannot delete the account you are using." -ForegroundColor Red
        return
    }
    if ((Read-Host "Delete '$name'? (Y/N)") -ne 'Y') {
        Write-Host "Cancelled."
        return
    }
    try {
        Remove-LocalUser -Name $name -ErrorAction Stop
        Write-Host "User '$name' deleted." -ForegroundColor Green
    } catch {
        Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

function PCMaintenance {
    while ($true) {
        Clear-Host
        Write-Output "[1] Clear temporary files (user and windows /temp folders)"
        Write-Output "[2] Clear browser and application cache and temp files"
        Write-Output "[3] Delete files in the Downloads folder older than a specified number of days"
        Write-Output "[4] Empty Recycle Bin"
        Write-Output "[5] Flush DNS Cache"
        Write-Output "[6] Run all clean-up tasks"
        Write-Output "[0] Back to Main Menu"
        $choice = "$(Read-Host 'Enter your choice')".Trim()
        switch ($choice) {
            "0" { return }
            default { Write-Host "Invalid or unavailable option." -ForegroundColor Red; Wait-AnyKey }
        }
    }
}


function Show-UsersAndGroups 
{
    Clear-Host
    Get-LocalUser | Format-Table Name, Enabled, Description
    Get-LocalGroup | Format-Table Name, Description
    Write-Output "Press any key to go back..."
    [Console]::ReadKey($true) | Out-Null
}

function Edit-GroupMembership 
{
    Clear-Host
    $user = Read-Host "Enter username"
    $group = Read-Host "Enter group name"
    $action = Read-Host "Add or Remove? (a/r)"

    try {
        if ($action -eq "a") 
        {
            Add-LocalGroupMember $group $user
            Write-Output "Added '$user' to '$group'."
        }
        elseif ($action -eq "r") 
        {
            Remove-LocalGroupMember $group $user
            Write-Output "Removed '$user' from '$group'."
        }
        else 
        {
            Write-Output "Invalid choice. Type 'a' or 'r' only."
        }
    }
    catch 
    {
        Write-Output "Error: $($_.Exception.Message)"
    }

    Write-Output "Press any key to go back..."
    [Console]::ReadKey($true) | Out-Null
}


function UserAndGroupManagement {
    while ($true) {
        Clear-Host
        Write-Output "[1] List all local users and groups"
        Write-Output "[2] Create a new local user"
        Write-Output "[3] Edit an existing user"
        Write-Output "[4] Delete a local user"
        Write-Output "[5] Add/Remove a user from a local group"
        Write-Output "[0] Back to Main Menu"
        
        $key = [Console]::ReadKey($true)  
        switch ($key.KeyChar) {
            "1" { Show-UsersAndGroups }
            "2" { New-UserAccount; Wait-AnyKey }
            "3" { Edit-UserAccount; Wait-AnyKey }
            "4" { Remove-UserAccount; Wait-AnyKey }
            "5" { New-LocalUserPrompt}
            "0" { return }
        }
    }
}

function ProcessAndService {
    while ($true) {
        Clear-Host
        Write-Output "[1] List the top running processes by CPU And Memory Usage"
        Write-Output "[2] Start/Stop a Process"
        Write-Output "[3] List services filtered by status"
        Write-Output "[4] Change a service startup type"
        Write-Output "[0] Back to Main Menu"
        $choice = "$(Read-Host 'Enter your choice')".Trim()
        switch ($choice) {
            "0" { return }
            default { Write-Host "Invalid or unavailable option." -ForegroundColor Red; Wait-AnyKey }
        }
    }
}

function MainMenu {
    while ($true) {
        Clear-Host
        Write-Output "[1] PC Maintenance and Cleanup"
        Write-Output "[2] Local User and Group Management"
        Write-Output "[3] Process and Service Management"
        Write-Output "[0] Exit"
        $choice = "$(Read-Host 'Enter your choice')".Trim()
        switch ($choice) {
            "1" { PCMaintenance }
            "2" { UserAndGroupManagement }
            "3" { ProcessAndService }
            "0" { return }
            default { Write-Host "Invalid choice." -ForegroundColor Red; Wait-AnyKey }
        }
    }
}

MainMenu