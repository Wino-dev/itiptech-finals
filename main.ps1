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
        $key = [Console]::ReadKey($true)  
        switch ($key.KeyChar) {
            "0" { return }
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
        $key = [Console]::ReadKey($true)  
        switch ($key.KeyChar) {
            "0" { return }
        }
    } 
}

function MainMenu {
    while ($true) {
        Clear-Host 
        Write-Output "[1] PC Maintenance and Cleanup"    
        Write-Output "[2] Local User and Group Management"
        Write-Output "[3] Process and Service"    
        Write-Output "[0] Exit"
        
        Write-Output "Last Pressed Key: $($key.KeyChar)"
        $key = [Console]::ReadKey($true)  
        switch ($key.KeyChar) {
            "1" { PCMaintenance }
            "2" { UserAndGroupManagement }
            "3" { ProcessAndService }
            "0" { return }
        }
    }
}

MainMenu