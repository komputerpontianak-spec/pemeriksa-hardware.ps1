# Pemeriksa Hardware - Teknisi Komputer Pontianak
# Hanya MEMBACA info perangkat. Tidak mengubah apa pun dan tidak mengirim data ke server.

# Alamat halaman Cek Hardware (halaman yang sudah dipublikasikan):
$PageUrl = 'https://www.teknisikomputerpontianak.com/p/cek-hardware.html'

Write-Host 'Membaca hardware komputer, mohon tunggu...' -ForegroundColor Cyan

$c = Get-CimInstance Win32_Processor | ForEach-Object {
  'CPU: ' + $_.Name.Trim() + ' (' + $_.NumberOfCores + ' core / ' + $_.NumberOfLogicalProcessors + ' thread)'
}https://www.teknisikomputerpontianak.com/p/cek-hardware.html

$d = Get-PhysicalDisk -ErrorAction SilentlyContinue | ForEach-Object {
  'DISK: ' + $_.FriendlyName + ' - ' + [math]::Round($_.Size/1GB) + ' GB (' + $_.MediaType + ' / ' + $_.BusType + ')'
}
if (-not $d) {
  $d = Get-CimInstance Win32_DiskDrive | ForEach-Object {
    'DISK: ' + $_.Model + ' - ' + [math]::Round($_.Size/1GB) + ' GB'
  }
}

$v = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
  'VOL: ' + $_.DeviceID + ' ' + [math]::Round($_.Size/1GB) + ' GB total, ' + [math]::Round($_.FreeSpace/1GB) + ' GB kosong'
}

$g = Get-CimInstance Win32_VideoController | ForEach-Object { 'GPU: ' + $_.Name }

$r = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum
$m = 'RAM: ' + [math]::Round($r/1GB) + ' GB'

$s = Get-CimInstance Win32_ComputerSystem
$p = 'PC: ' + $s.Manufacturer + ' ' + $s.Model
$o = 'OS: ' + (Get-CimInstance Win32_OperatingSystem).Caption

$t = (@($c) + @($d) + @($v) + @($g) + @($m, $p, $o)) -join '~'

$b = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($t)).Replace('+','-').Replace('/','_').TrimEnd('=')

Set-Clipboard -Value $t
Start-Process ($PageUrl + '#tkp=' + $b)
Write-Host 'Selesai. Hasil dibuka di browser.' -ForegroundColor Green
