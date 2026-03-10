Write-Host ('Download ya cli')
iex (New-Object System.Net.WebClient).DownloadString('https://storage.yandexcloud.net/yandexcloud-yc/install.ps1')

Write-Host ($ENV:UserProfile+'\yandex-cloud\bin')
