@echo off
:: Windows Defender Full Scan - One Click (runs as Admin, logs to Desktop)

:: Launch elevated PowerShell and run everything inside - no extra files needed
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Start-Process PowerShell -Verb RunAs -WindowStyle Normal -ArgumentList '-NoProfile -ExecutionPolicy Bypass -Command ^
    \"$ErrorActionPreference = ''Stop''; ^
      # Prepare log
      \$log = Join-Path \$env:USERPROFILE (\"Desktop\\DefenderScan_$(Get-Date -Format yyyyMMdd_HHmmss).log\"); ^
      Write-Output \"=== Windows Defender Full Scan ===\" | Tee-Object -FilePath \$log; ^
      Write-Output (\"Started: \" + (Get-Date)) | Tee-Object -FilePath \$log -Append; ^
      # Update definitions
      Write-Output \"Updating Defender signatures...\" | Tee-Object -FilePath \$log -Append; ^
      Update-MpSignature | Out-Null; ^
      # Optional: ensure removable drives are scanned
      Try { Set-MpPreference -DisableRemovableDriveScanning \$false } Catch { }; ^
      # Run Full Scan
      Write-Output \"Running Full Scan (this can take a while)...\" | Tee-Object -FilePath \$log -Append; ^
      Start-MpScan -ScanType FullScan; ^
      # Collect results
      Write-Output (\"Finished: \" + (Get-Date)) | Tee-Object -FilePath \$log -Append; ^
      \$detections = Get-MpThreatDetection -ErrorAction SilentlyContinue; ^
      if (\$detections) { ^
        Write-Output \"Threats detected:\" | Tee-Object -FilePath \$log -Append; ^
        \$detections | Format-Table -AutoSize | Out-String | Tee-Object -FilePath \$log -Append; ^
        Write-Host \"❗ Threats found. See log: \$log\"; ^
      } else { ^
        Write-Output \"No threats found.\" | Tee-Object -FilePath \$log -Append; ^
        Write-Host \"✅ Full scan complete. No threats found. Log: \$log\"; ^
      }; ^
      Read-Host \"Press Enter to close\" ^
    \"'"

