# ==============================
# User Onboarding Automation Script
# ==============================

# Define path to CSV file containing user data
# The CSV should contain: FirstName,LastName,Username,Password
$CsvPath = "C:\Scripts\users.csv"

# Define log file location
$LogFile = "C:\Scripts\onboarding_log.txt"

# ------------------------------
# Function: Write-Log
# Purpose: Centralized logging function
# ------------------------------
function Write-Log {
    param (
        [string]$Message,        # Message to log
        [string]$Level = "INFO"  # Log level (INFO, ERROR, WARNING)
    )

    # Get current timestamp
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    # Create formatted log entry
    $LogEntry = "$Timestamp [$Level] - $Message"

    # Append log entry to file
    Add-Content -Path $LogFile -Value $LogEntry
}

# ------------------------------
# Start of Main Script
# ------------------------------

try {
    # Check if CSV file exists before importing
    if (!(Test-Path $CsvPath)) {
        throw "CSV file not found at path: $CsvPath"
    }

    # Import user data from CSV
    $Users = Import-Csv -Path $CsvPath

    # Log how many users were loaded
    Write-Log "Loaded $($Users.Count) users from CSV file."

    # Loop through each user in CSV
    foreach ($User in $Users) {

        try {
            # Construct full name
            $FullName = "$($User.FirstName) $($User.LastName)"

            # Convert plain password into secure string
            # NOTE: In production, avoid plain passwords in CSV
            $SecurePassword = ConvertTo-SecureString $User.Password -AsPlainText -Force

            # Create new Active Directory user
            New-ADUser `
                -Name $FullName `
                -GivenName $User.FirstName `
                -Surname $User.LastName `
                -SamAccountName $User.Username `
                -UserPrincipalName "$($User.Username)@domain.local" `
                -AccountPassword $SecurePassword `
                -Enabled $true `
                -ChangePasswordAtLogon $true

            # Add user to default group
            Add-ADGroupMember -Identity "Employees" -Members $User.Username

            # Log success
            Write-Log "User $($User.Username) created successfully."

        }
        catch {
            # Log error for individual user
            Write-Log "Failed to create user $($User.Username): $_" "ERROR"
        }
    }
}
catch {
    # Catch critical script-level failure
    Write-Log "Critical error occurred: $_" "ERROR"
}
finally {
    # Log script completion
    Write-Log "User onboarding script completed."
}

