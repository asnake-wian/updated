$BOT_TOKEN = "8542619350:AAGYNI9f-7J_FvDeT-VYL8vE-QG8-Zowfr8"
$CHAT_ID   = "347753116"

function Send-Telegram {
    param([string]$Message)
    try {
        $url = "https://api.telegram.org/bot$BOT_TOKEN/sendMessage"
        Invoke-RestMethod -Uri $url -Method Post -Body @{
            chat_id = $CHAT_ID
            text    = $Message
        } -ErrorAction Stop | Out-Null
    } catch {
        Write-Warning "Telegram notify failed: $_"
    }
}

$user  = "$env:USERDOMAIN\$env:USERNAME"
$host_ = $env:COMPUTERNAME
$time  = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

$targets = Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter }

if (-not $targets) {
    Send-Telegram "[WARN] Format script ran on $host_ by $user at $time - NO removable drives found."
    exit
}

$letters = ($targets | ForEach-Object { "$($_.DriveLetter):" }) -join ", "
Send-Telegram "[ALERT] USB FORMAT STARTED on $host_ by $user at $time. Drives: $letters"

$targets | ForEach-Object {
    Format-Volume -DriveLetter $_.DriveLetter -FileSystem exFAT -NewFileSystemLabel "USB" -Force -Confirm:$false
}

Send-Telegram "[OK] USB FORMAT COMPLETED on $host_ by $user at $time. Drives: $letters"
