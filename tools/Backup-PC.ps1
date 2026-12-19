$ErrorActionPreference = 'Stop'
$log = Join-Path $env:LOCALAPPDATA 'PHANTOM'
New-Item -Path $log -ItemType Directory -Force | Out-Null
$connection = [System.Data.SqlClient.SqlConnection]::new('Server=.\SQLEXPRESS;Database=master;Integrated Security=True;Connect Timeout=30')
try {
    $connection.Open()
    $query = $connection.CreateCommand()
    $query.CommandTimeout = 1800
    $query.CommandText = "SELECT CONVERT(nvarchar(1024),SERVERPROPERTY('InstanceDefaultBackupPath'))"
    $folder = [string]$query.ExecuteScalar()
    if (-not [IO.Path]::IsPathRooted($folder)) { throw 'SQL backup path unavailable' }
    $file = Join-Path $folder ('PHANTOM_PCMComputerDB_'+(Get-Date -Format yyyyMMdd_HHmmss_fff)+'.bak')
    $query.CommandText = 'BACKUP DATABASE [PCMComputerDB] TO DISK=@file WITH COPY_ONLY, CHECKSUM; RESTORE VERIFYONLY FROM DISK=@file WITH CHECKSUM;'
    [void]$query.Parameters.AddWithValue('@file',$file)
    [void]$query.ExecuteNonQuery()
    $line = "$(Get-Date -Format s) OK $file"
    Add-Content -Path "$log\backup.log" -Value $line
    Write-Output $line
} catch {
    Add-Content -Path "$log\backup.log" -Value "$(Get-Date -Format s) ERROR $($_.Exception.Message)"
    throw
} finally { $connection.Dispose() }
